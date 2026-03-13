class AnthropicService
  MODEL        = 'claude-sonnet-4-20250514'
  MAX_TOKENS   = 1024
  MAX_RETRIES  = 3
  RETRY_DELAYS = [1, 2, 4].freeze

  def initialize
    @client = Anthropic::Client.new(api_key: ENV.fetch('ANTHROPIC_API_KEY'))
  end

  # ─────────────────────────────────────────────────────────────
  # PROMPT 1 — GENERATION
  # The simplest possible prompt. What makes it valuable is not
  # the prompt itself — it's capturing every metric every time.
  # Latency + tokens are the two numbers that compound over time.
  # ─────────────────────────────────────────────────────────────
  def generate(system_prompt:, user_prompt:)
    call_claude(system: system_prompt, user: user_prompt)
  end

  # ─────────────────────────────────────────────────────────────
  # PROMPT 2 — QUALITY JUDGE
  # Claude grading Claude. The rubric is the key design decision:
  # defining exactly what 1-10 means makes scores comparable
  # across runs, prompts, and time. Without a rubric, scores are
  # opinions. With a rubric, they become measurements.
  # ─────────────────────────────────────────────────────────────
  def judge(original_prompt:, response:)
    system = <<~PROMPT
      You are an expert AI output evaluator. Objectively assess the quality
      of an AI-generated response.

      Score on a scale of 1–10:
      1–3  = Poor (wrong, unhelpful, or harmful)
      4–6  = Acceptable (correct but meaningfully improvable)
      7–8  = Good (clear, accurate, helpful)
      9–10 = Excellent (exceptional clarity, insight, usefulness)

      Evaluate across: accuracy, helpfulness, clarity, conciseness.

      Respond ONLY with valid JSON. No markdown fences. No preamble.
      {
        "score": <integer 1-10>,
        "reasoning": "<2-3 sentence explanation>",
        "strengths": ["<strength>", "<strength>"],
        "weaknesses": ["<weakness or empty string if none>"]
      }
    PROMPT

    result = call_claude(
      system: system,
      user:   "Original prompt: #{original_prompt}\n\nAI Response:\n#{response}"
    )
    result.merge(parsed: parse_json_safely(result[:text]))
  end

  # ─────────────────────────────────────────────────────────────
  # PROMPT 3 — A/B COMPARATOR
  # Picks a winner between two prompt variants. "Always pick a
  # winner" is intentional — we want a decisive signal for the
  # team, not "it depends." Ties are not actionable.
  # ─────────────────────────────────────────────────────────────
  def compare(prompt:, response_a:, response_b:)
    system = <<~PROMPT
      You are an expert AI evaluator comparing two responses to the same prompt.
      Identify the objectively better response.

      Consider: accuracy, completeness, clarity, tone, practical usefulness.
      Be decisive. Always pick a winner. Never call it a tie.

      Respond ONLY with valid JSON. No markdown fences. No preamble.
      {
        "winner": "A" or "B",
        "reasoning": "<2-3 sentences explaining why the winner is better>",
        "a_strengths": ["<strength of A>"],
        "b_strengths": ["<strength of B>"]
      }
    PROMPT

    result = call_claude(
      system: system,
      user:   "Prompt: #{prompt}\n\nResponse A:\n#{response_a}\n\nResponse B:\n#{response_b}"
    )
    result.merge(parsed: parse_json_safely(result[:text]))
  end

  # ─────────────────────────────────────────────────────────────
  # PROMPT 4 — REGRESSION DETECTOR
  # The prompt I didn't plan but ended up needing.
  # When iterating on a prompt, you need to know if the new
  # version is actually worse — not just different. Silent
  # regressions are the hardest AI quality problem to catch.
  # ─────────────────────────────────────────────────────────────
  def detect_regression(prompt:, previous_outputs:, new_output:)
    system = <<~PROMPT
      You are a regression detector for AI systems. You will be given several
      previous outputs and one new output, all for the same prompt.

      Determine if the new output represents a meaningful regression — i.e.
      is it worse than the previous outputs?

      A regression is NOT just a different answer. It must be meaningfully
      worse in accuracy, helpfulness, tone, or completeness.

      Respond ONLY with valid JSON. No markdown fences. No preamble.
      {
        "has_regressed": true or false,
        "confidence": "high" or "medium" or "low",
        "explanation": "<2-3 sentences>",
        "suggested_action": "<what the team should do next>"
      }
    PROMPT

    previous_section = previous_outputs.each_with_index.map do |output, i|
      "Previous output #{i + 1}:\n#{output}"
    end.join("\n\n")

    result = call_claude(
      system: system,
      user:   "Prompt: #{prompt}\n\n#{previous_section}\n\nNew output:\n#{new_output}"
    )
    result.merge(parsed: parse_json_safely(result[:text]))
  end

  # ─────────────────────────────────────────────────────────────
  # PROMPT 5 — IMPROVEMENT SUGGESTER
  # Feed it real scores and weaknesses from the judge, and it
  # rewrites your prompt to address them. Using AI to improve
  # the prompts you feed to AI — the meta-layer.
  # ─────────────────────────────────────────────────────────────
  def suggest_improvement(system_prompt:, user_prompt:, recent_scores:, recent_weaknesses:)
    system = <<~PROMPT
      You are an expert prompt engineer. You will be given a prompt template
      and its recent quality scores and weaknesses from an AI judge.

      Rewrite the prompt to address the weaknesses and improve scores.

      Rules:
      - Keep the core intent of the original prompt
      - Do not make it dramatically longer unless the evidence demands it
      - Only improve what the data shows is broken
      - Be specific about what you changed and why

      Respond ONLY with valid JSON. No markdown fences. No preamble.
      {
        "improved_system_prompt": "<rewritten system prompt>",
        "improved_user_prompt": "<rewritten user prompt>",
        "changes_summary": ["<change 1>", "<change 2>"],
        "expected_improvements": ["<improvement 1>", "<improvement 2>"]
      }
    PROMPT

    avg_score = recent_scores.any? ? (recent_scores.sum.to_f / recent_scores.size).round(1) : 'N/A'

    user = <<~TEXT
      Current system prompt:
      #{system_prompt}

      Current user prompt:
      #{user_prompt}

      Recent scores: #{recent_scores.join(', ')} (avg: #{avg_score}/10)

      Recurring weaknesses:
      #{recent_weaknesses.uniq.map { |w| "- #{w}" }.join("\n")}
    TEXT

    result = call_claude(system: system, user: user)
    result.merge(parsed: parse_json_safely(result[:text]))
  end

  private

  # ─────────────────────────────────────────────────────────────
  # RELIABILITY PATTERN — exponential backoff with retry
  # Only retries on 429 (rate limit) and overload errors.
  # Raises immediately on 400/401/403 (bad request/auth errors).
  # This is the gap between a prototype and a production service.
  # ─────────────────────────────────────────────────────────────
  def with_retry
    retries = 0
    begin
      yield
    rescue Anthropic::RateLimitError, Anthropic::OverloadedError => e
      retries += 1
      raise e if retries > MAX_RETRIES
      sleep RETRY_DELAYS[retries - 1]
      retry
    end
  end

  def call_claude(system:, user:)
    start_ms = (Time.now.to_f * 1000).round

    response = with_retry do
      @client.messages(
        model:      MODEL,
        max_tokens: MAX_TOKENS,
        system:     system,
        messages:   [{ role: 'user', content: user }]
      )
    end

    {
      text:          response.content.first.text,
      latency_ms:    ((Time.now.to_f * 1000).round - start_ms),
      input_tokens:  response.usage.input_tokens,
      output_tokens: response.usage.output_tokens,
      model:         MODEL
    }
  end

  def parse_json_safely(text)
    JSON.parse(text.gsub(/```json|```/, '').strip, symbolize_names: true)
  rescue JSON::ParserError
    nil
  end
end
