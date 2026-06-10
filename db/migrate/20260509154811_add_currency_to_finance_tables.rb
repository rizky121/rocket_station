class AddCurrencyToFinanceTables < ActiveRecord::Migration[8.1]
  def change
    add_column :finance_accounts, :currency, :string, default: 'IDR'
    add_column :finance_records, :currency, :string, default: 'IDR'
    add_column :finance_record_templates, :currency, :string, default: 'IDR'
    add_column :finance_savings, :currency, :string, default: 'IDR'
    add_column :finance_saving_contributions, :currency, :string, default: 'IDR'
    add_column :finance_insurances, :currency, :string, default: 'IDR'
    add_column :finance_investments, :currency, :string, default: 'IDR'
    add_column :finance_investment_transactions, :currency, :string, default: 'IDR'
    add_column :finance_loans, :currency, :string, default: 'IDR'
    add_column :finance_loan_payments, :currency, :string, default: 'IDR'
    add_column :finance_taxes, :currency, :string, default: 'IDR'
  end
end
