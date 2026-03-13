class PromptTemplate < ApplicationRecord
  has_many :runs, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :user_prompt, presence: true

  scope :with_stats, -> {
    select(
      'prompt_templates.*',
      '(SELECT COUNT(*) FROM runs WHERE runs.prompt_template_id = prompt_templates.id) AS computed_run_count',
      '(SELECT ROUND(AVG(scores.score), 1) FROM scores INNER JOIN runs ON scores.run_id = runs.id WHERE runs.prompt_template_id = prompt_templates.id) AS avg_score'
    )
  }

  def avg_score
    runs.joins(:score).average('scores.score')&.round(1)
  end
end
