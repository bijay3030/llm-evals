class EvalCase < ApplicationRecord
  belongs_to :eval_suite
  has_many   :eval_results, dependent: :destroy

  validates :input_text, presence: true
end
