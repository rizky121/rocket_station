# AI Agent Execution Guide — Rocket Station Modules

## Project Conventions (Apply to Every Task)

- All Ruby files begin with `# frozen_string_literal: true`
- Model namespace modules live at `app/models/<module>.rb`
- Module models live in `app/models/<module>/` directory
- DB tables are prefixed `<module>_`
- `annotate` schema comments are auto-generated — do NOT write them manually
- Migrations use `rails g migration Create<Module><Model>` then edit the generated file
- Run `bin/rails db:migrate` after creating migrations
- Run `bundle exec annotate --models` after migrating to refresh schema comments
- Money columns use `monetize :<col>` (money-rails); store as `decimal(15,2)`
- Currency is always **IDR** — no `currency` column on any model
- Shrine uploaders live in `app/uploaders/`; use existing `AvatarUploader` as reference
- Grape representers inherit from `Grape::Entity`; live in `app/grape/api/representers/<module>/`
- Pundit policies live in `app/policies/<module>/`
- Services live in `app/services/<module>/`
- Sidekiq jobs live in `app/jobs/<module>/`
- RuboCop must pass: run `bundle exec rubocop -A` before finishing any phase

---

## Reference Files

| Plan | Path |
|---|---|
| Finance | `docs/plan/finance_module_plan.md` |
| Asset | `docs/plan/asset_module_plan.md` |
| Circle | `docs/plan/circle_module_plan.md` |
| Resource | `docs/plan/resource_module_plan.md` |
| Wireframes | `docs/plan/wireframes.md` |

---

# MODULE 1 — Finance (Priority 1)

> Full spec: `docs/plan/finance_module_plan.md`

## Phase 1 · Foundation

**Goal:** All tables exist, all base models load without error.

### Step 1 — Namespace module
Create `app/models/finance.rb`:
```ruby
# frozen_string_literal: true
module Finance; end
```

### Step 2 — Migrations (run in order)
Generate and edit each migration. Column specs are in the plan file.

```
bin/rails g migration CreateFinanceAccounts
bin/rails g migration CreateFinanceRecordTemplates
bin/rails g migration CreateFinanceRecords
bin/rails g migration CreateFinancePlannings
bin/rails g migration CreateFinanceSavings
bin/rails g migration CreateFinanceSavingContributions
bin/rails g migration CreateFinanceInsurances
bin/rails g migration CreateFinanceInvestments
bin/rails g migration CreateFinanceInvestmentTransactions
bin/rails g migration CreateFinanceLoans
bin/rails g migration CreateFinanceLoanPayments
bin/rails g migration CreateFinanceTaxes
bin/rails g migration CreateFinanceReports
bin/rails db:migrate
```

### Step 3 — Base models
Create each file in `app/models/finance/`. Every model must:
- Inherit from `ApplicationRecord`
- Set `self.table_name = 'finance_<plural>'` (Rails auto-infers for namespaced models; verify it resolves correctly)
- Include `acts_as_paranoid` where plan specifies `paranoia`
- Include `has_paper_trail` where plan specifies `paper_trail`
- Use `monetize :<col>` for all decimal money columns
- Define all `enum` declarations as per plan column specs

Key models with `aasm`: `Finance::Planning`, `Finance::Saving`, `Finance::Insurance`, `Finance::Investment`, `Finance::Loan`, `Finance::Tax`

### Step 4 — User model wiring
Add `has_many` associations to `app/models/user.rb` exactly as listed in the plan's "User Model Integration" section.

### Step 5 — Verify
```
bin/rails runner "puts Finance::Account.count"
bin/rails runner "puts Finance::Record.count"
bundle exec annotate --models
bundle exec rubocop -A
```

---

## Phase 2 · Core Tracking

**Goal:** Account + Record + RecordTemplate CRUD work end-to-end.

### Tasks
1. **`Finance::Account`** — validations: `name`, `account_type`, `user_id` presence. Add `scope :active`.
2. **`Finance::RecordTemplate`** — validations for `name`, `record_type`, `user_id`. Validate `recurrence_type` presence when `recurring: true`.
3. **`Finance::Record`** — validate `income_category` present when `record_type: :income`; `expense_category` present when `record_type: :expense`. Attach Shrine uploader for `attachments_data`.
4. **Service `app/services/finance/record_from_template.rb`**:
   - `.call(template, recorded_at: Date.today)` → returns an unsaved `Finance::Record` pre-filled from the template.

### Verify
```
bin/rails runner "Finance::RecordFromTemplate.call(Finance::RecordTemplate.first)"
bundle exec rubocop -A
```

---

## Phase 3 · Financial Sub-Modules

**Goal:** Planning, Savings, Insurance, Investments, Loans, Taxes all persist correctly.

### Tasks
1. **`Finance::Planning`** — `aasm` states: `draft → active → completed / cancelled`. Add scope `#actual_amount` that sums matching `Finance::Record` by category + period.
2. **`Finance::Saving`** — `aasm` states: `active → completed / paused / cancelled`. `after_create` on `SavingContribution` increments `Finance::Saving#current_amount`.
3. **`Finance::Insurance`** — Shrine uploader for `documents_data`.
4. **`Finance::Investment`** — `after_create` on `InvestmentTransaction` updates `Finance::Investment#current_value` and `#quantity`.
5. **`Finance::Loan`** — `after_create` on `LoanPayment` updates `Finance::Loan#total_paid`. Add `#outstanding` instance method. Shrine uploader for `documents_data`.
6. **Service `app/services/finance/loan_amortization.rb`** — `.schedule(loan)` returns array of `{ period, principal, interest, balance }` hashes.
7. **`Finance::Tax`** — `before_save` computes `taxable_income = gross_income - deductions`.

### Verify
```
bin/rails runner "Finance::LoanAmortization.schedule(Finance::Loan.first)"
bundle exec rubocop -A
```

---

## Phase 4 · Reports

**Goal:** Reports can be generated, cached, and exported.

### Tasks
1. **`Finance::Report`** — Shrine uploader for `file_data`.
2. **Service `app/services/finance/report_builder.rb`**:
   - `.build(user, report_type:, period_start:, period_end:)` — aggregates records and returns a `payload` hash matching the JSON structure in the plan.
3. **Job `app/jobs/finance/report_generation_job.rb`**:
   - `perform(user_id, report_type, period_start, period_end)` — calls `ReportBuilder`, finds or creates `Finance::Report`, stores payload and `generated_at`.
4. PDF export via `wicked_pdf`; Excel via `caxlsx`. Attach output to `Finance::Report#file_data` via Shrine.

### Verify
```
bin/rails runner "Finance::ReportGenerationJob.perform_now(User.first.id, 'monthly', '2026-05-01', '2026-05-31')"
```

---

## Phase 5 · API Layer

**Goal:** All Grape endpoints respond with correct JSON.

### Tasks
1. Create representers in `app/grape/api/representers/finance/` for each model.
2. Create search param classes in `app/grape/api/searches/finance/` using Ransack.
3. Mount Grape API endpoints (follow existing patterns in `app/grape/api/`).
4. Add Kaminari pagination (`grape-kaminari`).
5. Add Grape-swagger docs.

### Verify — test key endpoints
```
curl -X GET http://localhost:3000/api/finance/accounts \
  -H "Authorization: Bearer <token>"
curl -X GET http://localhost:3000/api/finance/records \
  -H "Authorization: Bearer <token>"
```

---

## Phase 6 · Authorization

**Goal:** Pundit policies enforce ownership; Loan counterparty read-only.

### Tasks
1. Create `app/policies/finance/` with a policy file per model.
2. Base rule: `record.user_id == user.id` for all CRUD.
3. **`Finance::LoanPolicy`** — `index?` and `show?` also return true when `record.counterparty_user_id == user.id`.

---

## Phase 7 · Frontend (Hotwire)

**Goal:** Key views render with Turbo Frames; forms use Stimulus.

### Tasks — reference wireframes in `docs/plan/wireframes.md` screens 1-A through 1-E
1. Finance dashboard (1-A) — period selector Stimulus controller, Turbo Frame for summary cards.
2. Records index (1-B) — Turbo Frame for paginated list, filter form.
3. Record form modal (1-C) — Turbo Frame modal, Stimulus for income/expense category toggle.
4. Report view (1-D) — period type tabs, export buttons.
5. Record Templates index (1-E).

---

# MODULE 2 — Asset (Priority 2)

> Full spec: `docs/plan/asset_module_plan.md`

## Phase 1 · Foundation

### Step 1 — Namespace module
Create `app/models/asset.rb`:
```ruby
# frozen_string_literal: true
module Asset; end
```

### Step 2 — Migrations
```
bin/rails g migration CreateAssetItems
bin/rails g migration CreateAssetReminders
bin/rails g migration CreateAssetServiceRecords
bin/rails g migration CreateAssetValuations
bin/rails db:migrate
```

`asset_items` uses STI — include `type` string column. Include both digital-specific and physical-specific nullable columns as listed in the plan.

### Step 3 — Models

**`Asset::Item`** (base):
- `self.table_name = 'asset_items'`
- `acts_as_paranoid`, `has_paper_trail`, `monetize :purchase_price, :current_value`
- Shrine uploader for `cover_image_data` and `documents_data`
- All enums: `asset_class`, `status`, `billing_cycle`, `condition`

**STI subclasses** (thin files):
```
app/models/asset/subscription.rb
app/models/asset/digital_license.rb
app/models/asset/online_account.rb
app/models/asset/vehicle.rb
app/models/asset/real_estate.rb
app/models/asset/household_item.rb
app/models/asset/equipment.rb
```
Each inherits from `Asset::Item`. Add subclass-specific validations (e.g. `Subscription` validates `billing_amount`, `next_billing_at` presence).

### Step 4 — User wiring
Add `has_many` to `user.rb` as listed in plan.

### Step 5 — Verify
```
bin/rails runner "puts Asset::Subscription.count; puts Asset::Vehicle.count"
bundle exec annotate --models && bundle exec rubocop -A
```

---

## Phase 2 · Reminder System

### Tasks
1. **`Asset::Reminder`** — `aasm` states: `pending → sent / dismissed / snoozed`. `snoozed → pending` (after snooze_until passes).
2. **Service `app/services/asset/reminder_auto_builder.rb`**:
   - `call(item)` — reads `next_billing_at`, `expires_at`, `warranty_expires_at`, `next_service_at` and idempotently creates/updates `Asset::Reminder` records with appropriate lead times (see plan's auto-reminder rules table).
   - Hooked via `after_save` on `Asset::Item`.
3. **Job `app/jobs/asset/reminder_notification_job.rb`**:
   - Runs daily. Query: `Asset::Reminder.where(status: :pending).where('remind_at <= ?', Time.current)`.
   - Send via `Asset::ReminderMailer#notify`. Update `notified_at`, `status = :sent`. Create next recurrence if applicable.
4. **Mailer `app/mailers/asset/reminder_mailer.rb`**.
5. **Service `app/services/asset/reminder_snooze.rb`**: sets `snooze_until`, status back to `pending`.
6. **`sidekiq-scheduler` config** — add daily 07:00 WIB entry for `Asset::ReminderNotificationJob`.

---

## Phase 3 · Service & Valuation Tracking

### Tasks
1. **`Asset::ServiceRecord`** — Shrine for `documents_data`, `monetize :cost`.
   - `after_create`: update parent `Asset::Item#last_service_at` and `#next_service_at`. Trigger `Asset::ReminderAutoBuilder.call(item)` to rebuild service reminder.
2. **`Asset::Valuation`** — `monetize :amount`.
   - `after_create`: update parent `Asset::Item#current_value` with `amount`.

---

## Phase 4 · API Layer
Same pattern as Finance Phase 5. Representers in `app/grape/api/representers/asset/`. Endpoint namespaces: `/api/assets/subscriptions`, `/api/assets/vehicles`, etc.

## Phase 5 · Authorization
Pundit: `record.user_id == user.id` for all asset policies.

## Phase 6 · Frontend (Hotwire)
Reference wireframes 2-A through 2-D. Key: Digital/Physical tab Stimulus controller on dashboard; Reminder inbox with Turbo Streams dismiss/snooze actions.

---

# MODULE 3 — Circle (Priority 3)

> Full spec: `docs/plan/circle_module_plan.md`

## Phase 1 · Foundation

### Step 1 — Namespace module
Create `app/models/circle.rb`:
```ruby
# frozen_string_literal: true
module Circle; end
```

### Step 2 — Migrations (in order)
```
bin/rails g migration CreateCircleGroups
bin/rails g migration CreateCircleContacts
bin/rails g migration CreateCircleContactGroups
bin/rails g migration CreateCircleRelationships
bin/rails g migration CreateCircleEvents
bin/rails g migration CreateCircleParticipants
bin/rails g migration CreateCircleInteractions
bin/rails db:migrate
```

Add unique index on `[contact_id, group_id]` in `circle_contact_groups`.
Add unique index on `[event_id, contact_id]` (partial, where contact_id IS NOT NULL) in `circle_participants`.

### Step 3 — Models
All 7 model files in `app/models/circle/`. Key points:
- `Circle::Contact` — `acts_as_paranoid`, `has_paper_trail`, Shrine for `avatar_data`
- `Circle::Group` — `acts_as_paranoid`, `acts_as_list scope: :user_id`
- `Circle::Event` — `acts_as_paranoid`, `has_paper_trail`, `aasm` for status, Shrine for `cover_image_data`
- `Circle::Participant` — `aasm` for `rsvp_status`
- `Circle::Relationship` — after_create/after_destroy hooks for mirror service

### Step 4 — User wiring
Add `has_many` to `user.rb` as listed in plan.

### Step 5 — Verify
```
bin/rails runner "puts Circle::Contact.count"
bundle exec annotate --models && bundle exec rubocop -A
```

---

## Phase 2 · Events & Participants

### Tasks
1. **`Circle::Event` `aasm`** states: `draft → upcoming → ongoing → completed / cancelled`.
2. **`Circle::Participant` `aasm`** RSVP transitions: `pending → accepted / declined / maybe`.
3. **Service `app/services/circle/participant_bulk_invite.rb`**:
   - `.call(event, contact_ids)` — `insert_all` with `on_conflict: :skip`. Returns `{ created:, skipped: }`.

---

## Phase 3 · Relationship Mirror & Interaction Log

### Tasks
1. **Service `app/services/circle/relationship_mirror.rb`**:
   - `.create_inverse(relationship)` — uses the inverse-map table from the plan to create the mirrored `Circle::Relationship`.
   - `.destroy_inverse(relationship)` — removes the mirror on destroy.
   - Hook via `after_create :create_mirror` and `after_destroy :destroy_mirror` on `Circle::Relationship`. Guard against infinite loops with a `skip_mirror` flag.
2. **`Circle::Interaction`** — optional `event_id` FK. Scope: `#recent(limit: 10)`.

---

## Phase 4 · API Layer
Representers in `app/grape/api/representers/circle/`. Endpoints: `/api/circle/contacts`, `/api/circle/events`, `/api/circle/events/:id/participants`, etc.

## Phase 5 · Authorization
Pundit: `record.user_id == user.id`. For `Circle::Participant` check `record.event.user_id == user.id`. For `Circle::Relationship` check `record.contact.user_id == user.id`.

## Phase 6 · Frontend (Hotwire)
Reference wireframes 3-A through 3-D. Key: contact list group-filter sidebar as Turbo Frame; event participant RSVP updates via Turbo Streams.

---

# MODULE 4 — Resource (Priority 4)

> Full spec: `docs/plan/resource_module_plan.md`

## Phase 1 · Foundation

### Step 1 — Namespace module
Create `app/models/resource.rb`:
```ruby
# frozen_string_literal: true
module Resource; end
```

### Step 2 — Migrations
```
bin/rails g migration CreateResourceCategories
bin/rails g migration CreateResourceCategoryHierarchies
bin/rails g migration CreateResourceItems
bin/rails g migration CreateResourcePermissions
bin/rails g migration CreateResourceTaggings
bin/rails g migration CreateResourceShareLinks
bin/rails db:migrate
```

`resource_category_hierarchies` columns are dictated by `closure_tree` — use `Resource::Category.create_hierarchy_table!` or the gem's migration generator.

Add unique index on `[item_id, grantee_id]` in `resource_permissions`.
Add unique index on `[item_id, taggable_type, taggable_id]` in `resource_taggings`.

### Step 3 — Models
5 model files in `app/models/resource/`. Key points:
- **`Resource::Category`** — `has_closure_tree order: :position, dependent: :destroy`, `acts_as_list scope: :parent_id`, `acts_as_paranoid`, `friendly_id :name, use: :slugged`
- **`Resource::Item`** — `acts_as_paranoid`, `has_paper_trail`, Shrine `ResourceUploader` for `file_data`. Add `before_create :set_file_metadata` to populate `file_name`, `file_size`, `mime_type` from Shrine metadata.
- **`Resource::Permission`** — `access_level` enum: `viewer`, `editor`
- **`Resource::Tagging`** — polymorphic `belongs_to :taggable`
- **`Resource::ShareLink`** — `before_create { self.token = SecureRandom.urlsafe_base64(24) }`; add `#valid_link?` instance method

### Step 4 — Shrine Uploader
Create `app/uploaders/resource_uploader.rb`. Include:
- Derivatives: `:thumbnail` (300×300 for images), `:preview` (800px wide for images)
- Metadata plugins: `determine_mime_type`, `store_dimensions` (images)
- Use `image_processing` + `mini_magick`

### Step 5 — User wiring
Add `has_many` entries to `user.rb` as listed in the plan.

### Step 6 — Verify
```
bin/rails runner "puts Resource::Category.count; puts Resource::Item.count"
bundle exec annotate --models && bundle exec rubocop -A
```

---

## Phase 2 · Category Tree

### Tasks
1. Validate `name` presence and uniqueness scoped to `[user_id, parent_id]`.
2. Add `#root_categories` scope: `Resource::Category.roots.where(user_id: user.id)`.
3. Seed default categories if desired (Work, Personal, Finance) via a data migration.
4. `friendly_id` — override `should_generate_new_friendly_id?` to regenerate on name change.

---

## Phase 3 · Access Control

### Tasks
1. **Service `app/services/resource/access_checker.rb`**:
   ```ruby
   def self.can_view?(user, item)
     return true if item.public?
     return true if item.user_id == user.id
     item.shared? && item.permissions.active.exists?(grantee_id: user.id)
   end
   ```
   Add `scope :active` to `Resource::Permission` filtering out expired records.
2. Pundit policies in `app/policies/resource/` using `AccessChecker`.

---

## Phase 4 · Tagging System

### Tasks
1. **`Resource::Tagging`** — allowed `taggable_type` values: `'Circle::Contact'`, `'Circle::Event'`, `'Resource::Category'`. Add validation.
2. **Service `app/services/resource/tagging_bulk_sync.rb`**:
   - `.sync(item, taggables)` — replaces all taggings for an item with the given taggable objects in one transaction.
3. Add reverse associations to `Circle::Contact` and `Circle::Event` (as listed in plan's Cross-Module Tagging section).

---

## Phase 5 · Share Links

### Tasks
1. **Service `app/services/resource/share_link_validator.rb`**:
   - `.valid?(link, password: nil)` — checks `revoked_at`, `expires_at`, `max_access_count`. Verifies `BCrypt::Password` if `password_digest` present.
2. **Public Grape endpoint** (no auth): `GET /api/resources/share/:token`
   - Calls `ShareLinkValidator.valid?`, increments `access_count`, streams file.

---

## Phase 6 · API Layer
Representers in `app/grape/api/representers/resource/`. Endpoints as listed in plan. Public share endpoint skips Devise/API auth.

## Phase 7 · Frontend (Hotwire)
Reference wireframes 4-A through 4-E. Key:
- File upload with Shrine direct upload + Stimulus progress bar controller.
- Category tree sidebar as persistent Turbo Frame.
- Permissions panel and share link modal as Turbo Frame overlays.

---

# Cross-Module Checklist

Run after completing each module:

```bash
bin/rails db:migrate:status          # all UP
bin/rails runner "User.first"        # app boots
bundle exec annotate --models        # schema annotations updated
bundle exec rubocop -A               # zero offences
bin/rails routes | grep <module>     # routes registered
```

Confirm in Rails console:
```ruby
user = User.first
# Finance
user.finance_accounts.count
user.finance_records.count
# Asset
user.asset_items.count
# Circle
user.circle_contacts.count
user.circle_events.count
# Resource
user.resource_items.count
user.resource_categories.count
```
