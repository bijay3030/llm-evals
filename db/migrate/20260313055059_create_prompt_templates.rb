class CreatePromptTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :prompt_templates do |t|
      t.string   :name,          null: false
      t.text     :system_prompt, null: false, default: 'You are a helpful AI assistant.'
      t.text     :user_prompt,   null: false
      t.text     :description
      t.string   :tags,          array: true, default: []
      t.integer  :run_count,     default: 0
      t.timestamps
    end
    add_index :prompt_templates, :name
  end
end
