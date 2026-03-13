class CreateRuns < ActiveRecord::Migration[7.2]
  def change
    create_table :runs do |t|
      t.references :prompt_template, null: true,  foreign_key: true
      t.text     :system_prompt,  null: false
      t.text     :user_prompt,    null: false
      t.text     :output_text
      t.string   :variant,        default: 'A'
      t.string   :model,          default: 'claude-sonnet-4-20250514'
      t.integer  :latency_ms
      t.integer  :input_tokens,   default: 0
      t.integer  :output_tokens,  default: 0
      t.string   :status,         default: 'pending'
      t.text     :error_message
      t.timestamps
    end
    add_index :runs, :status
    add_index :runs, :created_at
    add_index :runs, [:prompt_template_id, :created_at]
  end
end
