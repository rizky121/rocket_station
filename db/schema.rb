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

ActiveRecord::Schema[8.1].define(version: 2026_05_06_134113) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "activities", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "key"
    t.bigint "owner_id"
    t.string "owner_type"
    t.jsonb "parameters"
    t.bigint "recipient_id"
    t.string "recipient_type"
    t.bigint "trackable_id"
    t.string "trackable_type"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["owner_id", "owner_type"], name: "index_activities_on_owner_id_and_owner_type"
    t.index ["owner_type", "owner_id"], name: "index_activities_on_owner_type_and_owner_id"
    t.index ["recipient_id", "recipient_type"], name: "index_activities_on_recipient_id_and_recipient_type"
    t.index ["recipient_type", "recipient_id"], name: "index_activities_on_recipient_type_and_recipient_id"
    t.index ["trackable_id", "trackable_type"], name: "index_activities_on_trackable_id_and_trackable_type"
    t.index ["trackable_type", "trackable_id"], name: "index_activities_on_trackable_type_and_trackable_id"
  end

  create_table "ahoy_events", force: :cascade do |t|
    t.string "name"
    t.jsonb "properties"
    t.datetime "time"
    t.bigint "user_id"
    t.bigint "visit_id"
    t.index ["name", "time"], name: "index_ahoy_events_on_name_and_time"
    t.index ["properties"], name: "index_ahoy_events_on_properties", opclass: :jsonb_path_ops, using: :gin
    t.index ["user_id"], name: "index_ahoy_events_on_user_id"
    t.index ["visit_id"], name: "index_ahoy_events_on_visit_id"
  end

  create_table "ahoy_visits", force: :cascade do |t|
    t.string "app_version"
    t.string "browser"
    t.string "city"
    t.string "country"
    t.string "device_type"
    t.string "ip"
    t.text "landing_page"
    t.float "latitude"
    t.float "longitude"
    t.string "os"
    t.string "os_version"
    t.string "platform"
    t.text "referrer"
    t.string "referring_domain"
    t.string "region"
    t.datetime "started_at"
    t.text "user_agent"
    t.bigint "user_id"
    t.string "utm_campaign"
    t.string "utm_content"
    t.string "utm_medium"
    t.string "utm_source"
    t.string "utm_term"
    t.string "visit_token"
    t.string "visitor_token"
    t.index ["user_id"], name: "index_ahoy_visits_on_user_id"
    t.index ["visit_token"], name: "index_ahoy_visits_on_visit_token", unique: true
  end

  create_table "ewallet_accounts", force: :cascade do |t|
    t.datetime "active_at", precision: nil
    t.boolean "contra", default: false
    t.datetime "created_at", null: false
    t.bigint "currency_id"
    t.string "currency_name"
    t.datetime "deleted_at", precision: nil
    t.text "description"
    t.integer "entries_count"
    t.datetime "expired_at", precision: nil
    t.integer "flags", default: [], null: false, array: true
    t.datetime "frozen_at", precision: nil
    t.datetime "inactive_at", precision: nil
    t.datetime "last_amount_changed_at", precision: nil
    t.boolean "limited_time"
    t.string "name"
    t.datetime "should_expire_at", precision: nil
    t.string "state"
    t.string "type"
    t.datetime "updated_at", null: false
    t.bigint "wallet_id"
    t.index ["currency_id"], name: "index_ewallet_accounts_on_currency_id"
    t.index ["currency_name"], name: "index_ewallet_accounts_on_currency_name"
    t.index ["wallet_id"], name: "index_ewallet_accounts_on_wallet_id"
  end

  create_table "ewallet_amounts", force: :cascade do |t|
    t.bigint "account_id"
    t.decimal "amount", precision: 15, scale: 2
    t.datetime "created_at", null: false
    t.datetime "deleted_at", precision: nil
    t.bigint "entry_id"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_ewallet_amounts_on_account_id"
    t.index ["entry_id"], name: "index_ewallet_amounts_on_entry_id"
  end

  create_table "ewallet_currencies", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at", precision: nil
    t.bigint "issuer_id"
    t.string "issuer_type"
    t.string "name"
    t.string "symbol"
    t.datetime "updated_at", null: false
    t.index ["issuer_type", "issuer_id"], name: "index_ewallet_currencies_on_issuer_type_and_issuer_id"
  end

  create_table "ewallet_currency_rates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.decimal "rate"
    t.datetime "updated_at", null: false
  end

  create_table "ewallet_entries", force: :cascade do |t|
    t.integer "amounts_count"
    t.datetime "created_at", null: false
    t.bigint "currency_id"
    t.string "currency_name"
    t.date "date"
    t.datetime "deleted_at", precision: nil
    t.string "description"
    t.string "hash_number"
    t.bigint "reference_id"
    t.string "reference_type"
    t.string "state"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["currency_id"], name: "index_ewallet_entries_on_currency_id"
    t.index ["reference_type", "reference_id"], name: "index_ewallet_entries_on_reference_type_and_reference_id"
  end

  create_table "ewallet_issuers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at", precision: nil
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "ewallet_wallets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at", precision: nil
    t.bigint "holder_id"
    t.string "holder_type"
    t.bigint "issuer_id"
    t.string "issuer_type"
    t.string "number"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["holder_type", "holder_id"], name: "index_ewallet_wallets_on_holder_type_and_holder_id"
    t.index ["issuer_type", "issuer_id"], name: "index_ewallet_wallets_on_issuer_type_and_issuer_id"
  end

  create_table "kanban_checklist_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.bigint "checklist_id", null: false
    t.datetime "created_at", null: false
    t.boolean "is_done", default: false
    t.string "name", null: false
    t.integer "position"
    t.datetime "updated_at", null: false
    t.index ["checklist_id"], name: "index_kanban_checklist_items_on_checklist_id"
  end

  create_table "kanban_checklists", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.bigint "checkable_id", null: false
    t.string "checkable_type", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position"
    t.datetime "updated_at", null: false
    t.index ["checkable_type", "checkable_id"], name: "index_kanban_checklists_on_checkable"
  end

  create_table "kanban_spaces", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.jsonb "config"
    t.bigint "connectable_id"
    t.string "connectable_type"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "description"
    t.string "name"
    t.bigint "ownerable_id"
    t.string "ownerable_type"
    t.integer "position"
    t.string "slug"
    t.integer "status"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["connectable_type", "connectable_id"], name: "index_kanban_spaces_on_connectable"
    t.index ["deleted_at"], name: "index_kanban_spaces_on_deleted_at"
    t.index ["ownerable_type", "ownerable_id"], name: "index_kanban_spaces_on_ownerable"
    t.index ["status"], name: "index_kanban_spaces_on_status"
  end

  create_table "kanban_tasks", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.text "description"
    t.bigint "list_id", null: false
    t.string "name", null: false
    t.bigint "ownerable_id"
    t.string "ownerable_type"
    t.bigint "parent_id"
    t.integer "point", default: 1
    t.integer "position"
    t.integer "priority"
    t.integer "status"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_kanban_tasks_on_deleted_at"
    t.index ["list_id"], name: "index_kanban_tasks_on_list_id"
    t.index ["ownerable_type", "ownerable_id"], name: "index_kanban_tasks_on_ownerable"
    t.index ["parent_id"], name: "index_kanban_tasks_on_parent_id"
  end

  create_table "locations", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "name"
    t.bigint "parent_id"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["deleted_at"], name: "index_locations_on_deleted_at"
    t.index ["parent_id"], name: "index_locations_on_parent_id"
  end

  create_table "rbox_trx_accounts", force: :cascade do |t|
    t.datetime "active_at"
    t.boolean "contra", default: false
    t.datetime "created_at", null: false
    t.bigint "currency_id"
    t.string "currency_name"
    t.datetime "deleted_at"
    t.text "description"
    t.integer "entries_count"
    t.datetime "expired_at"
    t.integer "flags", default: [], null: false, array: true
    t.datetime "frozen_at"
    t.datetime "inactive_at"
    t.datetime "last_amount_changed_at"
    t.boolean "limited_time"
    t.string "name"
    t.datetime "should_expire_at"
    t.string "state"
    t.string "type"
    t.datetime "updated_at", null: false
    t.bigint "wallet_id"
    t.index ["currency_id"], name: "index_rbox_trx_accounts_on_currency_id"
    t.index ["wallet_id"], name: "index_rbox_trx_accounts_on_wallet_id"
  end

  create_table "rbox_trx_amounts", force: :cascade do |t|
    t.bigint "account_id"
    t.decimal "amount", precision: 15, scale: 2
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.bigint "entry_id"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_rbox_trx_amounts_on_account_id"
    t.index ["entry_id"], name: "index_rbox_trx_amounts_on_entry_id"
  end

  create_table "rbox_trx_currencies", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.bigint "issuer_id"
    t.string "issuer_type"
    t.string "name"
    t.string "symbol"
    t.datetime "updated_at", null: false
    t.index ["issuer_type", "issuer_id"], name: "index_rbox_trx_currencies_on_issuer"
  end

  create_table "rbox_trx_entries", force: :cascade do |t|
    t.integer "amounts_count"
    t.datetime "created_at", null: false
    t.bigint "currency_id"
    t.string "currency_name"
    t.date "date"
    t.datetime "deleted_at"
    t.string "description"
    t.string "hash_number"
    t.bigint "reference_id"
    t.string "reference_type"
    t.string "state"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["currency_id"], name: "index_rbox_trx_entries_on_currency_id"
    t.index ["reference_type", "reference_id"], name: "index_rbox_trx_entries_on_reference"
  end

  create_table "rbox_trx_issuers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "rbox_trx_wallets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "deleted_at"
    t.bigint "holder_id"
    t.string "holder_type"
    t.bigint "issuer_id"
    t.string "issuer_type"
    t.string "number"
    t.string "type"
    t.datetime "updated_at", null: false
    t.index ["holder_type", "holder_id"], name: "index_rbox_trx_wallets_on_holder"
    t.index ["issuer_type", "issuer_id"], name: "index_rbox_trx_wallets_on_issuer"
  end

  create_table "taggings", force: :cascade do |t|
    t.string "context", limit: 128
    t.datetime "created_at", precision: nil
    t.bigint "tag_id"
    t.bigint "taggable_id"
    t.string "taggable_type"
    t.bigint "tagger_id"
    t.string "tagger_type"
    t.index ["context"], name: "index_taggings_on_context"
    t.index ["tag_id", "taggable_id", "taggable_type", "context", "tagger_id", "tagger_type"], name: "taggings_idx", unique: true
    t.index ["tag_id"], name: "index_taggings_on_tag_id"
    t.index ["taggable_id", "taggable_type", "context"], name: "taggings_taggable_context_idx"
    t.index ["taggable_id", "taggable_type", "tagger_id", "context"], name: "taggings_idy"
    t.index ["taggable_id"], name: "index_taggings_on_taggable_id"
    t.index ["taggable_type", "taggable_id"], name: "index_taggings_on_taggable_type_and_taggable_id"
    t.index ["taggable_type"], name: "index_taggings_on_taggable_type"
    t.index ["tagger_id", "tagger_type"], name: "index_taggings_on_tagger_id_and_tagger_type"
    t.index ["tagger_id"], name: "index_taggings_on_tagger_id"
    t.index ["tagger_type", "tagger_id"], name: "index_taggings_on_tagger_type_and_tagger_id"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "taggings_count", default: 0
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.text "about"
    t.string "access_token", null: false
    t.string "address", null: false
    t.jsonb "api_auth"
    t.text "avatar_data"
    t.text "banner_data"
    t.bigint "city_id", null: false
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.string "contact_no"
    t.bigint "country_id", null: false
    t.datetime "created_at", null: false
    t.datetime "date_of_birth"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name", null: false
    t.string "gender"
    t.string "last_name", null: false
    t.integer "postcode", null: false
    t.jsonb "preferences"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.bigint "state_id", null: false
    t.string "status"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.integer "user_type", null: false
    t.string "username", null: false
    t.integer "visibility"
    t.index ["access_token"], name: "index_users_on_access_token", unique: true
    t.index ["city_id"], name: "index_users_on_city_id"
    t.index ["country_id"], name: "index_users_on_country_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["state_id"], name: "index_users_on_state_id"
    t.index ["user_type"], name: "index_users_on_user_type"
    t.index ["visibility"], name: "index_users_on_visibility"
  end

  create_table "versions", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.text "object"
    t.text "object_changes"
    t.text "params"
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "taggings", "tags"
end
