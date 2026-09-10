# frozen_string_literal: true

FactoryBot.define do
  factory :finance_account, class: 'Finance::Account' do
    association :user
    name { Faker::Bank.name }
    account_type { :bank }
    initial_balance { 1_000_000 }
    status { :active }
    is_default { false }
  end

  factory :finance_record, class: 'Finance::Record' do
    association :user
    association :account, factory: :finance_account
    record_type { :expense }
    amount { 50_000 }
    recorded_at { Time.current }
    description { Faker::Lorem.sentence }
    expense_category { :food_beverage }

    trait :income do
      record_type { :income }
      income_category { :salary }
      expense_category { nil }
    end

    trait :expense do
      record_type { :expense }
      expense_category { :food_beverage }
      income_category { nil }
    end

    trait :transfer do
      record_type { :transfer }
      association :transfer_to_account, factory: :finance_account
      income_category { nil }
      expense_category { nil }
    end
  end

  # Per plan: account is optional, record_type = income or expense only
  factory :finance_record_template, class: 'Finance::RecordTemplate' do
    association :user
    name { 'Daily Coffee' }
    record_type { :expense }
    amount { 25_000 }
    expense_category { :food_beverage }
    recurring { false }
  end

  # Per plan: status starts at draft, uses planned_amount/starts_at/ends_at/period_type
  factory :finance_planning, class: 'Finance::Planning' do
    association :user
    name { 'Monthly Food Budget' }
    record_type { :expense }
    expense_category { :food_beverage }
    period_type { :monthly }
    starts_at { Date.current.beginning_of_month }
    ends_at { Date.current.end_of_month }
    planned_amount { 3_000_000 }
    status { :draft }
  end

  factory :finance_saving, class: 'Finance::Saving' do
    association :user
    association :account, factory: :finance_account
    name { 'Emergency Fund' }
    target_amount { 10_000_000 }
    current_amount { 0 }
    status { :active }
  end

  factory :finance_saving_contribution, class: 'Finance::SavingContribution' do
    association :saving, factory: :finance_saving
    amount { 500_000 }
    contributed_at { Date.current }
  end

  factory :finance_insurance, class: 'Finance::Insurance' do
    association :user
    name { 'Life Insurance' }
    insurance_type { :life }
    provider { 'Allianz' }
    premium_amount { 500_000 }
    premium_period { :monthly }
    status { :active }
  end

  factory :finance_investment, class: 'Finance::Investment' do
    association :user
    name { 'S&P 500 ETF' }
    investment_type { :stock }
    initial_amount { 5_000_000 }
    current_value { 5_500_000 }
    status { :active }
  end

  # Per plan: transaction_type = buy, sell, dividend, interest, fee (no 'tax')
  factory :finance_investment_transaction, class: 'Finance::InvestmentTransaction' do
    association :investment, factory: :finance_investment
    transaction_type { :buy }
    amount { 1_000_000 }
    quantity { 10 }
    price_per_unit { 100_000 }
    transacted_at { Date.current }
  end

  # Per plan: status enum = active, paid_off, defaulted, written_off
  factory :finance_loan, class: 'Finance::Loan' do
    association :user
    loan_direction { :received }
    counterparty_name { 'Bank Mandiri' }
    principal_amount { 100_000_000 }
    interest_rate { 0.05 }
    interest_type { :flat }
    status { :active }
  end

  # Per plan: LoanPayment uses single 'amount', payment_type = principal/interest/combined
  factory :finance_loan_payment, class: 'Finance::LoanPayment' do
    association :loan, factory: :finance_loan
    payment_type { :combined }
    amount { 1_000_000 }
    paid_at { Date.current }
  end

  # Per plan: Tax has tax_year/tax_type, no 'name' column
  factory :finance_tax, class: 'Finance::Tax' do
    association :user
    tax_type { :income_tax }
    tax_year { 2024 }
    gross_income { 60_000_000 }
    deductions { 10_000_000 }
    tax_amount { 2_000_000 }
    status { :draft }
  end

  # Per plan: Report has report_type = daily/weekly/monthly/yearly, period_start/period_end
  factory :finance_report, class: 'Finance::Report' do
    association :user
    report_type { :monthly }
    period_start { Date.current.beginning_of_month }
    period_end { Date.current.end_of_month }
  end
end
