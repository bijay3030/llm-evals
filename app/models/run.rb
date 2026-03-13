class Run < ApplicationRecord
  belongs_to :prompt_template, optional: true
  has_one    :score, dependent: :destroy
  has_many   :eval_results, dependent: :nullify

  validates :system_prompt, :user_prompt, presence: true
  validates :variant, inclusion: { in: %w[A B] }
  validates :status,  inclusion: { in: %w[pending completed failed] }

  scope :completed,   -> { where(status: 'completed') }
  scope :recent,      -> { order(created_at: :desc) }
  scope :with_score,  -> { includes(:score) }
  scope :for_prompt,  ->(id) { where(prompt_template_id: id) }

  def scored?
    score.present?
  end
end
