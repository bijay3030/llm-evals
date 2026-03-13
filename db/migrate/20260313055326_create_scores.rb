class CreateScores < ActiveRecord::Migration[7.2]
  def change
    create_table :scores do |t|
      t.references :run,      null: false, foreign_key: true, index: false
      t.integer  :score,      null: false
      t.text     :reasoning
      t.string   :strengths,  array: true, default: []
      t.string   :weaknesses, array: true, default: []
      t.string   :scored_by,  default: 'auto'
      t.timestamps
    end
    add_index :scores, :run_id, unique: true
    add_index :scores, :score
  end
end
