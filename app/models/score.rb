class Score < ApplicationRecord
  belongs_to :run

  validates :score, numericality: { only_integer: true, in: 1..10 }
  validates :run_id, uniqueness: true
  validates :scored_by, inclusion: { in: %w[auto human] }

  scope :auto,  -> { where(scored_by: 'auto') }
  scope :human, -> { where(scored_by: 'human') }
end
