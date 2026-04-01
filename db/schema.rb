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

ActiveRecord::Schema[8.1].define(version: 2026_03_30_082034) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "locations", force: :cascade do |t|
    t.string "city"
    t.string "country"
    t.datetime "created_at", null: false
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "name", null: false
    t.string "place_id"
    t.text "place_types", default: [], array: true
    t.integer "plans_count", default: 0, null: false
    t.string "state"
    t.datetime "updated_at", null: false
    t.index ["latitude", "longitude"], name: "index_locations_on_latitude_and_longitude"
    t.index ["place_id"], name: "index_locations_on_place_id", unique: true
  end

  create_table "plan_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "plan_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["plan_id", "tag_id"], name: "index_plan_tags_on_plan_id_and_tag_id", unique: true
    t.index ["plan_id"], name: "index_plan_tags_on_plan_id"
    t.index ["tag_id"], name: "index_plan_tags_on_tag_id"
  end

  create_table "plans", force: :cascade do |t|
    t.jsonb "alternate_conditions", default: {}
    t.decimal "average_rating", precision: 3, scale: 2, default: "0.0"
    t.text "camera_types", default: [], array: true
    t.text "caption"
    t.datetime "created_at", null: false
    t.jsonb "edit_notes", default: {}
    t.bigint "forked_from_id"
    t.string "generation_status", default: "pending", null: false
    t.text "hook"
    t.boolean "is_public", default: true, null: false
    t.bigint "location_id", null: false
    t.integer "ratings_count", default: 0, null: false
    t.integer "shoots_count", default: 0, null: false
    t.string "skill_level", null: false
    t.string "solo_or_group"
    t.text "specific_request"
    t.string "story_theme"
    t.string "time_of_day"
    t.string "title", null: false
    t.integer "total_duration_seconds"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "vibe"
    t.string "video_intent"
    t.text "voiceover_script"
    t.index ["generation_status"], name: "index_plans_on_generation_status"
    t.index ["is_public"], name: "index_plans_on_is_public"
    t.index ["location_id", "average_rating"], name: "index_plans_on_location_id_and_average_rating", order: { average_rating: :desc }
    t.index ["location_id"], name: "index_plans_on_location_id"
    t.index ["user_id"], name: "index_plans_on_user_id"
  end

  create_table "ratings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "note"
    t.bigint "plan_id", null: false
    t.integer "score", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["plan_id", "user_id"], name: "index_ratings_on_plan_id_and_user_id", unique: true
    t.index ["plan_id"], name: "index_ratings_on_plan_id"
    t.index ["user_id"], name: "index_ratings_on_user_id"
  end

  create_table "shoot_sessions", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "plan_id", null: false
    t.datetime "result_added_at"
    t.string "result_url"
    t.jsonb "shot_data", default: []
    t.integer "shots_completed", default: 0, null: false
    t.integer "shots_skipped", default: 0, null: false
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["plan_id"], name: "index_shoot_sessions_on_plan_id"
    t.index ["user_id"], name: "index_shoot_sessions_on_user_id"
  end

  create_table "shots", force: :cascade do |t|
    t.text "beginner_note"
    t.string "camera_movement"
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.string "framing"
    t.bigint "plan_id", null: false
    t.integer "position", null: false
    t.text "pro_tip"
    t.text "purpose"
    t.string "shot_name", null: false
    t.datetime "updated_at", null: false
    t.text "voiceover_line"
    t.index ["plan_id", "position"], name: "index_shots_on_plan_id_and_position"
    t.index ["plan_id"], name: "index_shots_on_plan_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.text "camera_types", default: [], array: true
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "plans_generated_count", default: 0, null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "shoots_completed_count", default: 0, null: false
    t.string "skill_level", default: "beginner"
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "plan_tags", "plans"
  add_foreign_key "plan_tags", "tags"
  add_foreign_key "plans", "locations"
  add_foreign_key "plans", "plans", column: "forked_from_id"
  add_foreign_key "plans", "users"
  add_foreign_key "ratings", "plans"
  add_foreign_key "ratings", "users"
  add_foreign_key "shoot_sessions", "plans"
  add_foreign_key "shoot_sessions", "users"
  add_foreign_key "shots", "plans"
end
