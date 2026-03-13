class EvalResult < ApplicationRecord
  belongs_to :eval_case
  belongs_to :eval_suite
  belongs_to :run, optional: true

  validates :output_text, presence: true, unless: -> { status == 'pending' }
  validates :status, inclusion: { in: %w[pending completed failed] }

  def passed?
    score.present? && score >= 7
  end
end
