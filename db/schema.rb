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

ActiveRecord::Schema[8.1].define(version: 2026_12_01_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "ai_insights", force: :cascade do |t|
    t.bigint "patient_id", null: false
    t.bigint "requested_by_id", null: false
    t.string "kind", null: false
    t.integer "status", default: 0, null: false
    t.jsonb "content", default: {}, null: false
    t.string "prompt_version", null: false
    t.string "model"
    t.string "input_digest", null: false
    t.text "error_message"
    t.integer "provider_request_count", default: 0, null: false
    t.integer "input_tokens", default: 0, null: false
    t.integer "output_tokens", default: 0, null: false
    t.decimal "estimated_cost", precision: 10, scale: 6, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["patient_id", "created_at"], name: "index_ai_insights_on_patient_id_and_created_at"
    t.index ["patient_id", "kind"], name: "index_ai_insights_pending_per_patient_kind", unique: true, where: "(status = 0)"
    t.index ["patient_id"], name: "index_ai_insights_on_patient_id"
    t.index ["requested_by_id"], name: "index_ai_insights_on_requested_by_id"
    t.index ["status"], name: "index_ai_insights_on_status"
  end

  create_table "care_transitions", force: :cascade do |t|
    t.bigint "patient_id", null: false
    t.bigint "clinician_id", null: false
    t.integer "from_stage", null: false
    t.integer "to_stage", null: false
    t.text "reason", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["clinician_id"], name: "index_care_transitions_on_clinician_id"
    t.index ["patient_id"], name: "index_care_transitions_on_patient_id"
  end

  create_table "outcomes", force: :cascade do |t|
    t.bigint "patient_id", null: false
    t.string "label", null: false
    t.integer "score", null: false
    t.date "recorded_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["patient_id"], name: "index_outcomes_on_patient_id"
  end

  create_table "patients", force: :cascade do |t|
    t.string "reference", null: false
    t.string "name", null: false
    t.integer "stage", default: 0, null: false
    t.bigint "clinician_id", null: false
    t.date "next_action_on"
    t.string "next_action"
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["clinician_id"], name: "index_patients_on_clinician_id"
    t.index ["reference"], name: "index_patients_on_reference", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "ai_insights", "patients"
  add_foreign_key "ai_insights", "users", column: "requested_by_id"
  add_foreign_key "care_transitions", "patients"
  add_foreign_key "care_transitions", "users", column: "clinician_id"
  add_foreign_key "outcomes", "patients"
  add_foreign_key "patients", "users", column: "clinician_id"
end
