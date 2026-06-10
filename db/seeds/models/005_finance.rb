# frozen_string_literal: true

# Seeds for Finance Module
user = User.find_by(email: 'rizky.budi121@gmail.com') || User.first

unless user
  puts "Skipping Finance seeds: No user found."
  return
end

puts "Seeding Finance data for user: #{user.email}"

# 1. Accounts
bank_account = FactoryBot.create(:finance_account, 
  user: user, 
  name: 'Main Bank Account', 
  account_type: :bank, 
  initial_balance: 5_000_000, 
  is_default: true
)

cash_account = FactoryBot.create(:finance_account, 
  user: user, 
  name: 'Wallet (Cash)', 
  account_type: :cash, 
  initial_balance: 500_000
)

# 2. Savings
emergency_fund = FactoryBot.create(:finance_saving, 
  user: user, 
  account: bank_account, 
  name: 'Emergency Fund', 
  target_amount: 50_000_000
)

# 3. Records (Transactions)
# Some Income
FactoryBot.create(:finance_record, 
  user: user, 
  account: bank_account, 
  record_type: :income, 
  income_category: :salary, 
  amount: 15_000_000, 
  recorded_at: 1.month.ago,
  description: 'Monthly Salary'
)

# Some Expenses
[
  { name: 'Grocery Shopping', amount: 450_000, category: :food_beverage },
  { name: 'Electricity Bill', amount: 1_200_000, category: :utilities },
  { name: 'Internet Subscription', amount: 450_000, category: :subscription },
  { name: 'Dinner Out', amount: 250_000, category: :food_beverage }
].each do |item|
  FactoryBot.create(:finance_record, 
    user: user, 
    account: bank_account, 
    record_type: :expense, 
    expense_category: item[:category], 
    amount: item[:amount], 
    recorded_at: rand(1..20).days.ago,
    description: item[:name]
  )
end

# 4. Investments
FactoryBot.create(:finance_investment, 
  user: user, 
  name: 'Bitcoin', 
  investment_type: :crypto, 
  initial_amount: 10_000_000, 
  current_value: 12_500_000
)

# 5. Loans
FactoryBot.create(:finance_loan, 
  user: user, 
  loan_direction: :received, 
  counterparty_name: 'Mortgage Bank', 
  principal_amount: 500_000_000, 
  interest_rate: 0.08,
  interest_type: :reducing_balance,
  status: :active
)

puts "Finance data seeded successfully."
