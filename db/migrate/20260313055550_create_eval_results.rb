class CreateEvalResults < ActiveRecord::Migration[7.2]
  def change
    create_table :eval_results do |t|
      t.references :eval_case,   null: false, foreign_key: true
      t.references :eval_suite,  null: false, foreign_key: true
      t.references :run,         null: true,  foreign_key: true
      t.text     :output_text
      t.integer  :latency_ms
      t.integer  :input_tokens,  default: 0
      t.integer  :output_tokens, default: 0
      t.integer  :score
      t.text     :reasoning
      t.string   :status,        default: 'pending'
      t.timestamps
    end
    add_index :eval_results, [:eval_suite_id, :created_at]
  end
end
