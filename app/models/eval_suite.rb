class EvalSuite < ApplicationRecord
  has_many :eval_cases,   -> { order(:position) }, dependent: :destroy
  has_many :eval_results, dependent: :destroy

  validates :name, :system_prompt, presence: true

  accepts_nested_attributes_for :eval_cases, allow_destroy: true, reject_if: :all_blank

  def last_run_stats
    results = eval_results.where.not(status: 'pending').order(created_at: :desc).limit(eval_cases.count)
    return nil if results.empty?

    scored = results.select { |r| r.score.present? }
    {
      avg_score:     scored.any? ? (scored.sum(&:score).to_f / scored.size).round(1) : nil,
      avg_latency:   results.filter_map(&:latency_ms).then { |l| l.any? ? (l.sum / l.size).round : nil },
      pass_rate:     scored.any? ? ((scored.count { |r| r.score >= 7 }.to_f / scored.size) * 100).round : nil,
      total_tokens:  results.sum { |r| (r.input_tokens || 0) + (r.output_tokens || 0) },
      case_count:    results.size
    }
  end

  def running?
    status == 'running'
  end
end
