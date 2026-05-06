# Finance Module Plan — Rocket Station

## Overview

A personal financial planning module scoped per user. It covers income/expense tracking,
financial planning, savings, insurance, investments, loans, and taxes. Includes reusable
record templates with recurring-record generation and report output (daily, weekly, monthly, yearly).

All models live in `app/models/finance/`, tables are prefixed `finance_`, following the same
namespace pattern used by the `kanban` module.

### Decisions Locked In

| # | Question | Decision |
|---|---|---|
| 1 | Currency | **Single currency: IDR.** No exchange rate columns needed. |
| 2 | Record categories | **Fixed enum** — income categories and expense categories are separate enums. |
| 3 | Recurring records | **`RecordTemplate` flag** — templates with `recurring: true` drive a Sidekiq scheduled job (`Finance::RecurringRecordGenerationJob`) that creates records automatically. Recurrence schedule is configured on the template. |
| 4 | Multi-currency reporting | **N/A** — all amounts are IDR; no conversion needed. |
| 5 | Pundit policy scope | **Strictly personal** for all modules. **`Finance::Loan` only** may be shared with the correlated counterparty user (lender ↔ loaner). |

---

## Domain Model Map

```
User
 ├── Finance::Account               (wallet / bank account grouping)
 │    ├── Finance::Record           (income / expense ledger entries)
 │    └── Finance::Saving           (saving goals)
 │         └── Finance::SavingContribution
 ├── Finance::RecordTemplate        (reusable + recurring blueprints)
 ├── Finance::Planning              (budget goals per period & category)
 ├── Finance::Insurance             (insurance policies)
 ├── Finance::Investment            (investment portfolios)
 │    └── Finance::InvestmentTransaction
 ├── Finance::Loan                  (loans given or received; shared with counterparty)
 │    └── Finance::LoanPayment
 ├── Finance::Tax                   (annual tax records)
 └── Finance::Report                (generated/cached report metadata + file)
```

---

## Models & Tables

### 1. `finance_accounts` → `Finance::Account`

Central wallet / bank account that groups financial entries per user.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | `belongs_to :user` |
| `name` | string | e.g. "BCA Savings", "Cash" |
| `account_type` | integer enum | `cash`, `bank`, `credit_card`, `e_wallet`, `investment`, `loan`, `other` |
| `initial_balance` | decimal(15,2) | starting balance in IDR |
| `color` | string | hex color for UI |
| `icon` | string | icon identifier |
| `notes` | text | |
| `is_default` | boolean | default `false` |
| `status` | integer enum | `active`, `inactive`, `archived` |
| `deleted_at` | datetime | paranoia soft-delete |
| `created_at` / `updated_at` | datetime | |

> Currency is always **IDR** — no `currency` column required.

**Concerns / Gems:** `paranoia`, `money-rails` (`monetize :initial_balance`), `ransack`

---

### 2. `finance_records` → `Finance::Record`

Core income/expense ledger entry.

**Income categories (enum):**
`salary`, `freelance`, `business`, `investment_return`, `rental`, `gift`, `bonus`, `refund`, `other_income`

**Expense categories (enum):**
`food_beverage`, `transportation`, `housing`, `utilities`, `healthcare`, `education`, `entertainment`,
`clothing`, `personal_care`, `insurance_premium`, `loan_payment`, `savings_transfer`,
`tax_payment`, `shopping`, `travel`, `charity`, `subscription`, `other_expense`

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `account_id` | bigint FK | `Finance::Account` |
| `record_template_id` | bigint FK | nullable; source template if created from one |
| `record_type` | integer enum | `income`, `expense`, `transfer` |
| `income_category` | integer enum | set when `record_type = income`; nullable |
| `expense_category` | integer enum | set when `record_type = expense`; nullable |
| `amount` | decimal(15,2) | monetized, IDR |
| `recorded_at` | datetime | actual transaction datetime |
| `description` | text | |
| `reference_no` | string | receipt / invoice number |
| `attachments_data` | text | Shrine JSON |
| `transfer_to_account_id` | bigint FK | nullable, only for `transfer` type |
| `metadata` | jsonb | extensible key-value |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `paranoia`, `paper_trail`, `money-rails`, `shrine` (attachments), `ransack`

> Tags removed — categories are now fixed enums. `acts-as-taggable-on` not needed for records.

---

### 3. `finance_record_templates` → `Finance::RecordTemplate`

Reusable blueprints for frequently repeated records. When `recurring` is `true`, a Sidekiq
scheduled job uses this template to auto-generate `Finance::Record` entries.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `account_id` | bigint FK | nullable; default account to post to |
| `name` | string | display name, e.g. "Monthly Salary" |
| `record_type` | integer enum | `income`, `expense` |
| `income_category` | integer enum | nullable |
| `expense_category` | integer enum | nullable |
| `amount` | decimal(15,2) | default amount, IDR |
| `description` | text | |
| `recurring` | boolean | `false` by default |
| `recurrence_type` | integer enum | `daily`, `weekly`, `monthly`, `yearly`; nullable if not recurring |
| `recurrence_day` | integer | day-of-month (1–31) for `monthly`; day-of-week (0–6) for `weekly`; nullable |
| `recurrence_month` | integer | month (1–12), only for `yearly`; nullable |
| `recurrence_starts_at` | date | when recurring schedule begins |
| `recurrence_ends_at` | date | nullable; open-ended if null |
| `last_generated_at` | datetime | updated by job after each generation cycle |
| `metadata` | jsonb | |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Sidekiq Job:** `Finance::RecurringRecordGenerationJob`
- Runs on a schedule (e.g. daily at midnight via `sidekiq-scheduler`)
- Queries all `Finance::RecordTemplate.where(recurring: true)` where the next due date ≤ today
- Creates a `Finance::Record` per template and updates `last_generated_at`

**Concerns / Gems:** `paranoia`, `ransack`

---

### 4. `finance_plannings` → `Finance::Planning`

Budget plan for a given period, targeting a specific record category.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `name` | string | e.g. "Monthly Food Budget" |
| `record_type` | integer enum | `income`, `expense` |
| `income_category` | integer enum | nullable |
| `expense_category` | integer enum | nullable |
| `period_type` | integer enum | `daily`, `weekly`, `monthly`, `yearly`, `custom` |
| `starts_at` | date | |
| `ends_at` | date | |
| `planned_amount` | decimal(15,2) | IDR |
| `notes` | text | |
| `status` | integer enum | `draft`, `active`, `completed`, `cancelled` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Computed (not stored):** `actual_amount`, `variance`, `progress_percentage` — derived via scoped queries on `Finance::Record` filtered by category + period.

**Concerns / Gems:** `aasm` (status transitions), `paranoia`, `money-rails`, `ransack`

---

### 5. `finance_savings` → `Finance::Saving`

Saving goal tracker with contribution history.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `account_id` | bigint FK | linked savings account |
| `name` | string | e.g. "Emergency Fund" |
| `target_amount` | decimal(15,2) | IDR |
| `current_amount` | decimal(15,2) | auto-updated via `after_create` callback on contributions |
| `target_date` | date | |
| `icon` | string | |
| `color` | string | |
| `notes` | text | |
| `status` | integer enum | `active`, `completed`, `paused`, `cancelled` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

#### `finance_saving_contributions` → `Finance::SavingContribution`

| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `saving_id` | bigint FK | |
| `amount` | decimal(15,2) | positive = deposit, negative = withdrawal |
| `contributed_at` | date | |
| `notes` | text | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `aasm`, `paranoia`, `paper_trail`, `money-rails`

---

### 6. `finance_insurances` → `Finance::Insurance`

Insurance policy records.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `name` | string | policy name |
| `provider` | string | insurance company |
| `policy_number` | string | |
| `insurance_type` | integer enum | `life`, `health`, `vehicle`, `property`, `education`, `other` |
| `coverage_amount` | decimal(15,2) | sum insured, IDR |
| `premium_amount` | decimal(15,2) | premium per period, IDR |
| `premium_period` | integer enum | `monthly`, `quarterly`, `semi_annual`, `annual` |
| `starts_at` | date | |
| `ends_at` | date | renewal date |
| `next_payment_at` | date | next premium due |
| `beneficiary` | string | |
| `notes` | text | |
| `documents_data` | text | Shrine JSON |
| `status` | integer enum | `active`, `expired`, `cancelled`, `claimed` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `aasm`, `paranoia`, `shrine`, `paper_trail`, `money-rails`

---

### 7. `finance_investments` → `Finance::Investment`

Investment portfolio tracker.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `name` | string | instrument / portfolio name |
| `investment_type` | integer enum | `stock`, `mutual_fund`, `crypto`, `bonds`, `gold`, `real_estate`, `p2p`, `other` |
| `platform` | string | broker/platform name |
| `initial_amount` | decimal(15,2) | total capital invested, IDR |
| `current_value` | decimal(15,2) | latest valuation, IDR |
| `quantity` | decimal(20,6) | shares / units / grams |
| `average_price` | decimal(15,6) | cost basis per unit, IDR |
| `started_at` | date | |
| `notes` | text | |
| `metadata` | jsonb | custom fields (ticker, ISIN, etc.) |
| `status` | integer enum | `active`, `closed`, `suspended` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

#### `finance_investment_transactions` → `Finance::InvestmentTransaction`

| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `investment_id` | bigint FK | |
| `transaction_type` | integer enum | `buy`, `sell`, `dividend`, `interest`, `fee` |
| `amount` | decimal(15,2) | IDR |
| `quantity` | decimal(20,6) | |
| `price_per_unit` | decimal(15,6) | IDR |
| `transacted_at` | date | |
| `notes` | text | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `aasm`, `paranoia`, `paper_trail`, `money-rails`

---

### 8. `finance_loans` → `Finance::Loan`

Loan management (given or received). **Only model with cross-user visibility.**

**Counterparty linkage:** `counterparty_user_id` optionally links to another `User` record
if the counterparty is also a system user. Pundit policy grants the counterparty user
read-only access to the loan and its payments.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | the user who owns this loan record |
| `loan_direction` | integer enum | `given` (this user is lender), `received` (this user is borrower) |
| `counterparty_name` | string | name of the other party |
| `counterparty_user_id` | bigint FK | nullable; links to `User` if counterparty is a system user |
| `principal_amount` | decimal(15,2) | IDR |
| `interest_rate` | decimal(8,4) | annual % rate |
| `interest_type` | integer enum | `flat`, `reducing_balance`, `none` |
| `disbursed_at` | date | |
| `due_at` | date | |
| `total_paid` | decimal(15,2) | auto-updated via `LoanPayment` callbacks |
| `notes` | text | |
| `documents_data` | text | Shrine JSON |
| `status` | integer enum | `active`, `paid_off`, `defaulted`, `written_off` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

> `outstanding` is computed as `principal_amount - total_paid` and not stored.

#### `finance_loan_payments` → `Finance::LoanPayment`

| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `loan_id` | bigint FK | |
| `payment_type` | integer enum | `principal`, `interest`, `combined` |
| `amount` | decimal(15,2) | IDR |
| `paid_at` | date | |
| `notes` | text | |
| `created_at` / `updated_at` | datetime | |

**Pundit policy:**
- `user_id == current_user.id` → full CRUD
- `counterparty_user_id == current_user.id` → read-only (`show`, `index`)

**Concerns / Gems:** `aasm`, `paranoia`, `paper_trail`, `shrine`, `money-rails`

---

### 9. `finance_taxes` → `Finance::Tax`

Annual tax record per user.

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `tax_year` | integer | e.g. 2025 |
| `tax_type` | integer enum | `income_tax`, `vat`, `property_tax`, `other` |
| `gross_income` | decimal(15,2) | IDR |
| `deductions` | decimal(15,2) | IDR |
| `taxable_income` | decimal(15,2) | stored computed: `gross_income - deductions` |
| `tax_rate` | decimal(8,4) | effective rate % |
| `tax_amount` | decimal(15,2) | total owed, IDR |
| `tax_paid` | decimal(15,2) | amount already paid |
| `refund_amount` | decimal(15,2) | expected / received refund |
| `filed_at` | date | filing date |
| `due_at` | date | deadline |
| `notes` | text | |
| `documents_data` | text | Shrine JSON |
| `status` | integer enum | `draft`, `filed`, `paid`, `refunded`, `overdue` |
| `deleted_at` | datetime | |
| `created_at` / `updated_at` | datetime | |

**Concerns / Gems:** `aasm`, `paranoia`, `shrine`, `paper_trail`, `money-rails`

---

### 10. `finance_reports` → `Finance::Report`

Metadata store for generated reports (cache index + export file).

**Columns:**
| Column | Type | Notes |
|---|---|---|
| `id` | bigint PK | |
| `user_id` | bigint FK | |
| `report_type` | integer enum | `daily`, `weekly`, `monthly`, `yearly` |
| `period_start` | date | |
| `period_end` | date | |
| `payload` | jsonb | serialized report data (see structure below) |
| `generated_at` | datetime | |
| `file_data` | text | Shrine JSON (PDF / Excel export) |
| `created_at` / `updated_at` | datetime | |

---

## File Structure

```
app/
├── models/
│   ├── finance.rb                              ← namespace module
│   └── finance/
│       ├── account.rb
│       ├── record.rb
│       ├── record_template.rb
│       ├── planning.rb
│       ├── saving.rb
│       ├── saving_contribution.rb
│       ├── insurance.rb
│       ├── investment.rb
│       ├── investment_transaction.rb
│       ├── loan.rb
│       ├── loan_payment.rb
│       ├── tax.rb
│       └── report.rb
├── jobs/
│   └── finance/
│       ├── report_generation_job.rb
│       └── recurring_record_generation_job.rb  ← NEW (recurring templates)
├── grape/
│   └── api/
│       ├── representers/
│       │   └── finance/
│       │       ├── account_representer.rb
│       │       ├── record_representer.rb
│       │       ├── record_template_representer.rb
│       │       ├── planning_representer.rb
│       │       ├── saving_representer.rb
│       │       ├── insurance_representer.rb
│       │       ├── investment_representer.rb
│       │       ├── loan_representer.rb
│       │       ├── tax_representer.rb
│       │       └── report_representer.rb
│       └── searches/
│           └── finance/
│               ├── record_search.rb
│               ├── planning_search.rb
│               ├── loan_search.rb
│               └── report_search.rb
└── services/
    └── finance/
        ├── report_builder.rb               ← daily/weekly/monthly/yearly aggregation
        ├── record_from_template.rb         ← instantiate a Record from a RecordTemplate
        ├── recurring_record_scheduler.rb   ← next-due-date calculator for templates
        └── loan_amortization.rb            ← repayment schedule calculator
```

---

## Migrations (Order)

1. `create_finance_accounts`
2. `create_finance_record_templates`
3. `create_finance_records`
4. `create_finance_plannings`
5. `create_finance_savings`
6. `create_finance_saving_contributions`
7. `create_finance_insurances`
8. `create_finance_investments`
9. `create_finance_investment_transactions`
10. `create_finance_loans`
11. `create_finance_loan_payments`
12. `create_finance_taxes`
13. `create_finance_reports`

---

## Key Gem Usages Per Model

| Model | `aasm` | `paranoia` | `paper_trail` | `money-rails` | `shrine` | `ransack` |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| Account | – | ✓ | – | ✓ | – | ✓ |
| Record | – | ✓ | ✓ | ✓ | ✓ | ✓ |
| RecordTemplate | – | ✓ | – | ✓ | – | ✓ |
| Planning | ✓ | ✓ | – | ✓ | – | ✓ |
| Saving | ✓ | ✓ | ✓ | ✓ | – | ✓ |
| Insurance | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Investment | ✓ | ✓ | ✓ | ✓ | – | ✓ |
| Loan | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Tax | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Report | – | – | – | – | ✓ | – |

> `acts-as-taggable-on` is **not** used in the Finance module — categories are fixed enums.

---

## Recurring Record Generation

`Finance::RecurringRecordScheduler` — pure service, no AR calls:
- Given a `RecordTemplate`, computes the **next due date** based on `recurrence_type`,
  `recurrence_day`, `recurrence_month`, `recurrence_starts_at`, and `last_generated_at`.

`Finance::RecurringRecordGenerationJob` (Sidekiq):
- Runs **daily at 00:05 WIB** (configured via `sidekiq-scheduler`).
- Loads all non-deleted templates where `recurring = true` AND `recurrence_ends_at` is null
  or in the future.
- Delegates to `Finance::RecordFromTemplate` for each template whose next due date ≤ today.
- Updates `last_generated_at` after successful creation.

---

## Report Generation Strategy

`Finance::ReportBuilder` service, called by `Finance::ReportGenerationJob`:

**Period scoping (PostgreSQL):**
| Type | WHERE clause |
|---|---|
| `daily` | `recorded_at::date = :date` |
| `weekly` | `recorded_at BETWEEN :week_start AND :week_end` |
| `monthly` | `EXTRACT(month FROM recorded_at) = :m AND EXTRACT(year FROM recorded_at) = :y` |
| `yearly` | `EXTRACT(year FROM recorded_at) = :y` |

**Report payload (jsonb) structure:**
```json
{
  "period": { "type": "monthly", "start": "2026-05-01", "end": "2026-05-31" },
  "currency": "IDR",
  "summary": {
    "total_income": 10000000,
    "total_expense": 6500000,
    "net": 3500000,
    "savings_contributed": 500000
  },
  "by_income_category": [
    { "category": "salary", "amount": 9000000 }
  ],
  "by_expense_category": [
    { "category": "food_beverage", "amount": 1200000 },
    { "category": "transportation", "amount": 500000 }
  ],
  "by_account": [
    { "account": "BCA Savings", "balance": 8000000 }
  ],
  "planning_compliance": [
    { "planning": "Monthly Food Budget", "planned": 1500000, "actual": 1200000, "variance": 300000, "progress_pct": 80 }
  ],
  "investments_summary": { "total_value": 25000000, "total_gain": 3000000 },
  "loans_summary": { "outstanding": 5000000, "due_this_period": 500000 },
  "savings_summary": { "total_goal": 50000000, "current": 15000000 },
  "taxes_summary": { "tax_year": 2026, "tax_amount": 2500000, "paid": 1000000 }
}
```

**Export formats:** PDF via `wicked_pdf`, Excel via `caxlsx`. Files stored via `Shrine` on `Finance::Report`.

---

## Pundit Policy Summary

| Model | Owner (`user_id`) | Counterparty |
|---|---|---|
| Account | Full CRUD | — |
| Record | Full CRUD | — |
| RecordTemplate | Full CRUD | — |
| Planning | Full CRUD | — |
| Saving / SavingContribution | Full CRUD | — |
| Insurance | Full CRUD | — |
| Investment / InvestmentTransaction | Full CRUD | — |
| **Loan / LoanPayment** | Full CRUD | Read-only (`index`, `show`) if `counterparty_user_id == current_user.id` |
| Tax | Full CRUD | — |
| Report | Full CRUD | — |

---

## User Model Integration

Add to `app/models/user.rb`:

```ruby
# Finance
has_many :finance_accounts,          class_name: 'Finance::Account',          dependent: :destroy
has_many :finance_records,           class_name: 'Finance::Record',           dependent: :destroy
has_many :finance_record_templates,  class_name: 'Finance::RecordTemplate',   dependent: :destroy
has_many :finance_plannings,         class_name: 'Finance::Planning',         dependent: :destroy
has_many :finance_savings,           class_name: 'Finance::Saving',           dependent: :destroy
has_many :finance_insurances,        class_name: 'Finance::Insurance',        dependent: :destroy
has_many :finance_investments,       class_name: 'Finance::Investment',       dependent: :destroy
has_many :finance_loans,             class_name: 'Finance::Loan',             dependent: :destroy
# Loans where this user is the counterparty (read-only, no dependent destroy)
has_many :finance_counterparty_loans, class_name: 'Finance::Loan',
                                       foreign_key: :counterparty_user_id
has_many :finance_taxes,             class_name: 'Finance::Tax',              dependent: :destroy
has_many :finance_reports,           class_name: 'Finance::Report',           dependent: :destroy
```

---

## Grape API Namespaces

| Resource | Endpoints |
|---|---|
| Accounts | `GET/POST /api/finance/accounts`, `GET/PATCH/DELETE /api/finance/accounts/:id` |
| Records | `GET/POST /api/finance/records`, `GET/PATCH/DELETE /api/finance/records/:id` |
| Record Templates | `GET/POST /api/finance/record_templates`, `GET/PATCH/DELETE /api/finance/record_templates/:id` |
| Plannings | `GET/POST /api/finance/plannings`, `GET/PATCH/DELETE /api/finance/plannings/:id` |
| Savings | `GET/POST /api/finance/savings`, `GET/PATCH/DELETE /api/finance/savings/:id` |
| Saving Contributions | `POST /api/finance/savings/:id/contributions` |
| Insurances | `GET/POST /api/finance/insurances`, `GET/PATCH/DELETE /api/finance/insurances/:id` |
| Investments | `GET/POST /api/finance/investments`, `GET/PATCH/DELETE /api/finance/investments/:id` |
| Investment Transactions | `POST /api/finance/investments/:id/transactions` |
| Loans | `GET/POST /api/finance/loans`, `GET/PATCH/DELETE /api/finance/loans/:id` |
| Loan Payments | `POST /api/finance/loans/:id/payments` |
| Taxes | `GET/POST /api/finance/taxes`, `GET/PATCH/DELETE /api/finance/taxes/:id` |
| Reports | `GET /api/finance/reports`, `POST /api/finance/reports/generate` |

---

## Implementation Phases

### Phase 1 — Foundation
- Migrations for all 13 tables
- Base models in `app/models/finance/` with validations, enums, associations, `paranoia`
- `finance.rb` namespace module
- User model wiring (`has_many` + counterparty loan association)

### Phase 2 — Core Tracking
- `Finance::Account` CRUD
- `Finance::RecordTemplate` CRUD (with recurring fields)
- `Finance::Record` CRUD + `Finance::RecordFromTemplate` service
- `Finance::RecurringRecordGenerationJob` + `Finance::RecurringRecordScheduler`

### Phase 3 — Financial Sub-Modules
- Planning (with budget compliance scopes)
- Savings + contributions
- Insurance
- Investments + transactions
- Loans + payments + `Finance::LoanAmortization` service
- Taxes

### Phase 4 — Reports
- `Finance::ReportBuilder` service (all four period types)
- `Finance::ReportGenerationJob` (Sidekiq)
- PDF export (`wicked_pdf`)
- Excel export (`caxlsx`)
- `Finance::Report` caching model

### Phase 5 — API Layer
- Grape endpoints + Grape::Entity representers for all resources
- Ransack search integration
- Kaminari pagination
- Grape-swagger documentation

### Phase 6 — Authorization
- Pundit policies for all Finance models
- `Finance::LoanPolicy` with counterparty read-only scope

### Phase 7 — Frontend (Hotwire)
- Dashboard summary (Turbo Frames)
- Record / Template CRUD forms (Stimulus)
- Report viewer with period selector (daily / weekly / monthly / yearly toggle)
