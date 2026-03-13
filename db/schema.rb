# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_03_13_055550) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "eval_cases", force: :cascade do |t|
    t.bigint "eval_suite_id", null: false
    t.text "input_text", null: false
    t.text "expected_output"
    t.integer "position", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["eval_suite_id", "position"], name: "index_eval_cases_on_eval_suite_id_and_position"
    t.index ["eval_suite_id"], name: "index_eval_cases_on_eval_suite_id"
  end

  create_table "eval_results", force: :cascade do |t|
    t.bigint "eval_case_id", null: false
    t.bigint "eval_suite_id", null: false
    t.bigint "run_id"
    t.text "output_text"
    t.integer "latency_ms"
    t.integer "input_tokens", default: 0
    t.integer "output_tokens", default: 0
    t.integer "score"
    t.text "reasoning"
    t.string "status", default: "pending"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["eval_case_id"], name: "index_eval_results_on_eval_case_id"
    t.index ["eval_suite_id", "created_at"], name: "index_eval_results_on_eval_suite_id_and_created_at"
    t.index ["eval_suite_id"], name: "index_eval_results_on_eval_suite_id"
    t.index ["run_id"], name: "index_eval_results_on_run_id"
  end

  create_table "eval_suites", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.text "system_prompt", null: false
    t.datetime "last_run_at"
    t.string "status", default: "idle"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "prompt_templates", force: :cascade do |t|
    t.string "name", null: false
    t.text "system_prompt", default: "You are a helpful AI assistant.", null: false
    t.text "user_prompt", null: false
    t.text "description"
    t.string "tags", default: [], array: true
    t.integer "run_count", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_prompt_templates_on_name"
  end

  create_table "runs", force: :cascade do |t|
    t.bigint "prompt_template_id"
    t.text "system_prompt", null: false
    t.text "user_prompt", null: false
    t.text "output_text"
    t.string "variant", default: "A"
    t.string "model", default: "claude-sonnet-4-20250514"
    t.integer "latency_ms"
    t.integer "input_tokens", default: 0
    t.integer "output_tokens", default: 0
    t.string "status", default: "pending"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_runs_on_created_at"
    t.index ["prompt_template_id", "created_at"], name: "index_runs_on_prompt_template_id_and_created_at"
    t.index ["prompt_template_id"], name: "index_runs_on_prompt_template_id"
    t.index ["status"], name: "index_runs_on_status"
  end

  create_table "scores", force: :cascade do |t|
    t.bigint "run_id", null: false
    t.integer "score", null: false
    t.text "reasoning"
    t.string "strengths", default: [], array: true
    t.string "weaknesses", default: [], array: true
    t.string "scored_by", default: "auto"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["run_id"], name: "index_scores_on_run_id", unique: true
    t.index ["score"], name: "index_scores_on_score"
  end

  add_foreign_key "eval_cases", "eval_suites"
  add_foreign_key "eval_results", "eval_cases"
  add_foreign_key "eval_results", "eval_suites"
  add_foreign_key "eval_results", "runs"
  add_foreign_key "runs", "prompt_templates"
  add_foreign_key "scores", "runs"
end
