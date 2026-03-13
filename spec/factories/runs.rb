FactoryBot.define do
  factory :run do
    system_prompt { 'You are a helpful AI assistant.' }
    user_prompt   { Faker::Lorem.question }
    output_text   { Faker::Lorem.paragraph }
    variant       { 'A' }
    model         { 'claude-sonnet-4-20250514' }
    latency_ms    { rand(200..2000) }
    input_tokens  { rand(50..500) }
    output_tokens { rand(50..300) }
    status        { 'completed' }

    trait :with_prompt_template do
      association :prompt_template
    end

    trait :variant_b do
      variant { 'B' }
    end

    trait :failed do
      status        { 'failed' }
      output_text   { nil }
      error_message { 'API rate limit exceeded' }
    end
  end
end
