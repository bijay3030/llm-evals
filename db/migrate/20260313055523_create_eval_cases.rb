class CreateEvalCases < ActiveRecord::Migration[7.2]
  def change
    create_table :eval_cases do |t|
      t.references :eval_suite,      null: false, foreign_key: true
      t.text     :input_text,        null: false
      t.text     :expected_output
      t.integer  :position,          default: 0
      t.timestamps
    end
    add_index :eval_cases, [:eval_suite_id, :position]
  end
end
