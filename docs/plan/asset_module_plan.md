# Asset Module Plan — Rocket Station

## Overview

A personal asset management module scoped per user. It tracks both **digital assets**
(subscriptions, digital licenses, online memberships) and **physical assets**
(vehicles, real estate, household tools, equipment). The module includes detailed
asset information storage, valuation history, service/maintenance logs, and a
**reminder system** (subscription renewal, service due, expiration alerts) powered
by Sidekiq.

All models live in `app/models/asset/`, tables are prefixed `asset_`,
following the same namespace pattern used by `kanban` and `finance`.

---

## Domain Model Map

```
User
 └── Asset::Item                    (STI base — single table: asset_items)
      ├── Asset::Subscription       (digital — e.g. Netflix, Spotify)
      ├── Asset::DigitalLicense     (digital — software, domain, SSL cert)
      ├── Asset::OnlineAccount      (digital — memberships, cloud storage)
      ├── Asset::Vehicle            (physical — car, motorcycle, bicycle)
      ├── Asset::RealEstate         (physical — land, house, apartment)
      ├── Asset::HouseholdItem      (physical — furniture, appliances)
      └── Asset::Equipment          (physical — tools, electronics, machinery)

Asset::Reminder                     (reminder entries per item; belongs_to Asset::Item)
Asset::ServiceRecord                (maintenance / repair history; physical assets)
Asset::Valuation                    (value snapshots over time per item)
```

---

## Models & Tables

### 1. `asset_items` → `Asset::Item` (STI Base)

Single table backing all asset subtypes via Rails STI (`type` column).

**Shared columns (all subtypes):**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | `belongs_to :user` |
| `type` | string | STI discriminator (`Asset::Subscription`, `Asset::Vehicle`, etc.) |
| `asset_class` | integer enum | `digital`, `physical` |
| `name` | string | asset display name |
| `description` | text | full description |
| `external_url` | string | product page, official site, dashboard link |
| `notes` | text | freeform user notes |
| `provider` | string | vendor / brand / platform name |
| `status` | integer enum | `active`, `inactive`, `expired`, `disposed`, `sold` |
| `acquired_at` | date | purchase / activation date |
| `purchase_price` | decimal(15,2) | IDR; original acquisition cost |
| `current_value` | decimal(15,2) | IDR; manually maintained or updated via `Asset::Valuation` |
| `cover_image_data` | text | Shrine JSON |
| `documents_data` | text | Shrine JSON (receipts, warranties, manuals) |
| `metadata` | jsonb | flexible type-specific extra fields |
| `deleted_at` | datetime | paranoia soft-delete |
| `created_at` / `updated_at` | datetime | |

**Digital-specific columns (nullable for physical subtypes):**
| Column | Type | Notes |
|---|---|---|
| `billing_cycle` | integer enum | `monthly`, `quarterly`, `semi_annual`, `annual`, `lifetime`, `one_time` |
| `billing_amount` | decimal(15,2) | IDR; recurring payment amount |
| `next_billing_at` | date | next payment due date |
| `expires_at` | date | subscription / license expiry date |
| `license_key` | string | encrypted; for `Asset::DigitalLicense` |
| `seat_count` | integer | number of seats / user slots |

**Physical-specific columns (nullable for digital subtypes):**
| Column | Type | Notes |
|---|---|---|
| `brand` | string | manufacturer / maker |
| `model_name` | string | product model name |
| `manufacture_year` | integer | year of manufacture |
| `serial_number` | string | hardware serial / chassis number |
| `condition` | integer enum | `new`, `excellent`, `good`, `fair`, `poor` |
| `physical_location` | string | where the asset is kept |
| `warranty_expires_at` | date | end of warranty coverage |
| `last_service_at` | date | date of most recent service (denormalized for fast queries) |
| `next_service_at` | date | upcoming scheduled service date |

> Currency is always **IDR** — no `currency` column required.

---

### STI Subclasses

#### `Asset::Subscription < Asset::Item`
Tracks recurring digital services (e.g. Netflix, Spotify, Adobe CC, cloud storage).
- Uses: `billing_cycle`, `billing_amount`, `next_billing_at`, `expires_at`, `seat_count`
- Key reminders: `renewal` (before `next_billing_at`), `expiration` (before `expires_at`)

#### `Asset::DigitalLicense < Asset::Item`
Tracks one-time or yearly software/domain/SSL licenses.
- Uses: `expires_at`, `license_key`, `seat_count`, `billing_cycle` (for annual renewals)
- Key reminders: `expiration` (before `expires_at`)

#### `Asset::OnlineAccount < Asset::Item`
Tracks paid memberships, professional accounts, cloud accounts.
- Uses: `expires_at`, `billing_cycle`, `billing_amount`, `next_billing_at`
- Key reminders: `renewal`, `expiration`

#### `Asset::Vehicle < Asset::Item`
Tracks cars, motorcycles, bicycles, boats.
- Uses: `brand`, `model_name`, `manufacture_year`, `serial_number`, `condition`,
  `warranty_expires_at`, `last_service_at`, `next_service_at`
- `metadata` suggestions: `{ plate_number, fuel_type, transmission, mileage_km }`
- Key reminders: `service` (before `next_service_at`), `expiration` (e.g. road tax/STNK)

#### `Asset::RealEstate < Asset::Item`
Tracks land, houses, apartments, commercial property.
- Uses: `physical_location`, `condition`, `warranty_expires_at`
- `metadata` suggestions: `{ certificate_number, land_area_m2, building_area_m2, address }`
- Key reminders: `expiration` (certificate/permit expiry), `service` (annual inspection)

#### `Asset::HouseholdItem < Asset::Item`
Tracks furniture, home appliances, electronics.
- Uses: `brand`, `model_name`, `serial_number`, `condition`, `warranty_expires_at`,
  `last_service_at`, `next_service_at`
- Key reminders: `service`, `expiration` (warranty)

#### `Asset::Equipment < Asset::Item`
Tracks tools, machinery, professional equipment, instruments.
- Uses: `brand`, `model_name`, `serial_number`, `condition`, `warranty_expires_at`,
  `last_service_at`, `next_service_at`
- Key reminders: `service`, `expiration`

---

### 2. `asset_reminders` → `Asset::Reminder`

Reminder entries attached to any `Asset::Item`.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Asset::Item'` |
| `reminder_type` | integer enum | `renewal`, `service`, `expiration`, `custom` |
| `label` | string | custom label (used when `reminder_type = custom`) |
| `remind_at` | datetime | when the notification should fire |
| `status` | integer enum | `pending`, `sent`, `dismissed`, `snoozed` |
| `notified_at` | datetime | nullable; when notification was actually sent |
| `snooze_until` | datetime | nullable; set when snoozed |
| `recurrence` | integer enum | `none`, `daily`, `weekly`, `monthly`, `yearly` |
| `notes` | text | optional context |
| `created_at` / `updated_at` | datetime | |

**Reminder lifecycle:**
1. Created manually by user, or auto-generated when an asset is created/updated
   (e.g. creating a `Subscription` auto-creates a `renewal` reminder 7 days before `next_billing_at`).
2. `Asset::ReminderNotificationJob` (Sidekiq, runs daily at 07:00 WIB) finds all
   `pending` reminders where `remind_at <= now`.
3. Sends notification → updates `notified_at`, sets `status = sent`.
4. If `recurrence != none`, a new `Asset::Reminder` is created for the next cycle.
5. User can `dismiss` or `snooze` (sets `snooze_until`, status back to `pending`).

**Auto-reminder rules per subclass:**
| Asset Type | Auto-created Reminder | Lead Time |
|---|---|---|
| Subscription | `renewal` before `next_billing_at` | 7 days |
| Subscription | `expiration` before `expires_at` | 14 days |
| DigitalLicense | `expiration` before `expires_at` | 30 days |
| OnlineAccount | `renewal` before `next_billing_at` | 7 days |
| Vehicle | `service` before `next_service_at` | 14 days |
| Vehicle | `expiration` before `warranty_expires_at` | 30 days |
| RealEstate | `expiration` for permit/certificate via `metadata` | 60 days |
| HouseholdItem | `service` before `next_service_at` | 7 days |
| HouseholdItem | `expiration` before `warranty_expires_at` | 30 days |
| Equipment | `service` before `next_service_at` | 7 days |
| Equipment | `expiration` before `warranty_expires_at` | 30 days |

> Auto-reminder creation is handled by an `after_save` callback in `Asset::Item`
> that calls `Asset::ReminderAutoBuilder` service.

**Concerns / Gems:** `aasm` (status transitions on `status`), `ransack`

---

### 3. `asset_service_records` → `Asset::ServiceRecord`

Maintenance, repair, and inspection history — primarily for physical assets.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Asset::Item'` |
| `service_type` | integer enum | `maintenance`, `repair`, `inspection`, `upgrade`, `cleaning`, `calibration`, `other` |
| `serviced_at` | date | actual service date |
| `service_provider` | string | workshop / technician / company name |
| `cost` | decimal(15,2) | IDR; total service cost |
| `description` | text | what was done |
| `documents_data` | text | Shrine JSON (invoices, service reports) |
| `next_service_at` | date | nullable; recommended next service |
| `mileage_km` | integer | nullable; vehicle odometer reading at service time |
| `notes` | text | |
| `created_at` / `updated_at` | datetime | |

> When a `ServiceRecord` is saved with `next_service_at` present, an `after_create` callback
> updates `asset_items.last_service_at` and `asset_items.next_service_at` on the parent item,
> and rebuilds the `service` reminder.

**Concerns / Gems:** `paranoia`, `paper_trail`, `shrine`, `money-rails`

---

### 4. `asset_valuations` → `Asset::Valuation`

Point-in-time value snapshots for any asset. Allows tracking depreciation or appreciation over time.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `item_id` | bigint FK | `belongs_to :item, class_name: 'Asset::Item'` |
| `amount` | decimal(15,2) | IDR; estimated value at this point in time |
| `valuation_method` | integer enum | `purchase_price`, `market_estimate`, `appraisal`, `insurance_value`, `depreciated`, `manual` |
| `valued_at` | date | date of this valuation |
| `notes` | text | source, appraiser, market reference, etc. |
| `created_at` / `updated_at` | datetime | |

> When a valuation is saved, `after_create` callback updates `asset_items.current_value`
> to the latest valuation amount.

**Concerns / Gems:** `paper_trail`, `money-rails`

---

## File Structure

```
app/
├── models/
│   ├── asset.rb                               ← namespace module
│   └── asset/
│       ├── item.rb                            ← STI base class
│       ├── subscription.rb
│       ├── digital_license.rb
│       ├── online_account.rb
│       ├── vehicle.rb
│       ├── real_estate.rb
│       ├── household_item.rb
│       ├── equipment.rb
│       ├── reminder.rb
│       ├── service_record.rb
│       └── valuation.rb
├── jobs/
│   └── asset/
│       └── reminder_notification_job.rb       ← Sidekiq; fires due reminders
├── mailers/
│   └── asset/
│       └── reminder_mailer.rb                 ← ActionMailer for reminder emails
├── grape/
│   └── api/
│       ├── representers/
│       │   └── asset/
│       │       ├── item_representer.rb
│       │       ├── reminder_representer.rb
│       │       ├── service_record_representer.rb
│       │       └── valuation_representer.rb
│       └── searches/
│           └── asset/
│               ├── item_search.rb
│               └── reminder_search.rb
└── services/
    └── asset/
        ├── reminder_auto_builder.rb           ← builds reminders from item attributes
        └── reminder_snooze.rb                 ← snooze logic + reschedule
```

---

## Migrations (Order)

1. `create_asset_items`
2. `create_asset_reminders`
3. `create_asset_service_records`
4. `create_asset_valuations`

---

## Key Gem Usages Per Model

| Model | `aasm` | `paranoia` | `paper_trail` | `money-rails` | `shrine` | `ransack` |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| Item (all STI) | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| Reminder | ✓ | – | – | – | – | ✓ |
| ServiceRecord | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| Valuation | – | – | ✓ | ✓ | – | – |

---

## Reminder Notification System

### Job: `Asset::ReminderNotificationJob`
- **Schedule:** daily at **07:00 WIB** via `sidekiq-scheduler`
- **Logic:**
  1. Query `Asset::Reminder.where(status: :pending).where('remind_at <= ?', Time.current)`
     also checking snoozed reminders where `snooze_until <= Time.current`.
  2. For each reminder, call `Asset::ReminderMailer.notify(reminder).deliver_later`.
  3. Update `reminder.notified_at = Time.current`, `reminder.status = :sent`.
  4. If `reminder.recurrence != 'none'`, create the next occurrence via `Asset::ReminderAutoBuilder`.

### Service: `Asset::ReminderAutoBuilder`
- Called from `Asset::Item` `after_save` (when relevant date fields change) and from the job (recurring).
- Idempotent — finds-or-creates reminders; does not duplicate.
- Accepts `item`, `reminder_type`, `lead_days`, `recurrence` as parameters.
- Computes `remind_at = target_date - lead_days.days`.

### Snooze Flow (`Asset::ReminderSnooze`)
- Accepts `reminder`, `duration` (e.g. `1.day`, `3.days`, `1.week`).
- Sets `snooze_until = Time.current + duration`, `status = :snoozed`.

---

## User Model Integration

Add to `app/models/user.rb`:

```ruby
# Assets
has_many :asset_items,          class_name: 'Asset::Item',          dependent: :destroy
has_many :asset_subscriptions,  class_name: 'Asset::Subscription',  dependent: :destroy
has_many :asset_licenses,       class_name: 'Asset::DigitalLicense', dependent: :destroy
has_many :asset_vehicles,       class_name: 'Asset::Vehicle',        dependent: :destroy
has_many :asset_real_estates,   class_name: 'Asset::RealEstate',     dependent: :destroy
has_many :asset_reminders,      class_name: 'Asset::Reminder',       through: :asset_items,
                                 source: :reminders
```

---

## Grape API Namespaces

| Resource | Endpoints |
|---|---|
| Items (all types) | `GET /api/assets/items` — filterable by `type`, `asset_class`, `status` |
| Subscriptions | `GET/POST /api/assets/subscriptions`, `GET/PATCH/DELETE /api/assets/subscriptions/:id` |
| Digital Licenses | `GET/POST /api/assets/digital_licenses`, `GET/PATCH/DELETE /api/assets/digital_licenses/:id` |
| Online Accounts | `GET/POST /api/assets/online_accounts`, `GET/PATCH/DELETE /api/assets/online_accounts/:id` |
| Vehicles | `GET/POST /api/assets/vehicles`, `GET/PATCH/DELETE /api/assets/vehicles/:id` |
| Real Estates | `GET/POST /api/assets/real_estates`, `GET/PATCH/DELETE /api/assets/real_estates/:id` |
| Household Items | `GET/POST /api/assets/household_items`, `GET/PATCH/DELETE /api/assets/household_items/:id` |
| Equipment | `GET/POST /api/assets/equipment`, `GET/PATCH/DELETE /api/assets/equipment/:id` |
| Reminders | `GET /api/assets/reminders`, `POST /api/assets/items/:id/reminders`, `PATCH/DELETE /api/assets/reminders/:id` |
| Service Records | `GET/POST /api/assets/items/:id/service_records`, `GET/PATCH/DELETE /api/assets/service_records/:id` |
| Valuations | `GET/POST /api/assets/items/:id/valuations` |

---

## Pundit Policy

All asset data is strictly personal: `user_id == current_user.id` on every policy.
No cross-user sharing for this module.

---

## Integration with Finance Module

The Asset module has intentional **loose coupling** with Finance:

| Asset Action | Finance Impact |
|---|---|
| Subscription billing recorded | User may optionally create a `Finance::Record` (expense, `subscription` category) — not automatic |
| Service record cost logged | User may optionally create a `Finance::Record` (expense, `transportation` or other category) |
| Asset sold | User may optionally create a `Finance::Record` (income) |

> No hard foreign keys between `asset_*` and `finance_*` tables. The `metadata` jsonb
> on `Asset::Item` may optionally store a `finance_record_id` for reference.

---

## Implementation Phases

### Phase 1 — Foundation
- Migration for `asset_items` (with all shared + type-specific columns)
- Migration for `asset_reminders`, `asset_service_records`, `asset_valuations`
- `asset.rb` namespace module
- `Asset::Item` base class with all enums, `paranoia`, `paper_trail`, `money-rails`, `shrine`
- All 7 STI subclasses (thin files, add subclass-specific validations)
- User model `has_many` wiring

### Phase 2 — Reminder System
- `Asset::Reminder` model with `aasm` state machine
- `Asset::ReminderAutoBuilder` service
- `Asset::ReminderNotificationJob` Sidekiq job + `sidekiq-scheduler` config entry
- `Asset::ReminderMailer` ActionMailer

### Phase 3 — Service & Valuation Tracking
- `Asset::ServiceRecord` with `after_create` callback updating parent `Asset::Item`
- `Asset::Valuation` with `after_create` callback updating `current_value`
- `Asset::ReminderSnooze` service

### Phase 4 — API Layer
- Grape endpoints + Grape::Entity representers for all resources
- Ransack filters (`item_search.rb`, `reminder_search.rb`)
- Kaminari pagination
- Grape-swagger documentation

### Phase 5 — Authorization
- Pundit policies for `Asset::Item`, `Asset::Reminder`, `Asset::ServiceRecord`, `Asset::Valuation`

### Phase 6 — Frontend (Hotwire)
- Asset dashboard grouped by `asset_class` (Digital / Physical tabs)
- Per-type detail views (Turbo Frames)
- Reminder inbox / timeline view (Turbo Streams for real-time updates)
- Service history timeline for physical assets
- Valuation chart (line chart of value over time)
