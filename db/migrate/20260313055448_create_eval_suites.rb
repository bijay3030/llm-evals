class CreateEvalSuites < ActiveRecord::Migration[7.2]
  def change
    create_table :eval_suites do |t|
      t.string   :name,          null: false
      t.text     :description
      t.text     :system_prompt, null: false
      t.datetime :last_run_at
      t.string   :status,        default: 'idle'
      t.timestamps
    end
  end
end
