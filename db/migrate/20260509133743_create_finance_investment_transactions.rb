class CreateFinanceInvestmentTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_investment_transactions, id: :uuid do |t|
      t.references :investment, null: false, foreign_key: { to_table: :finance_investments }, type: :uuid
      t.integer :transaction_type
      t.decimal :amount_cents, precision: 15, scale: 2
      t.decimal :quantity, precision: 20, scale: 6
      t.decimal :price_per_unit_cents, precision: 15, scale: 6
      t.date :transacted_at
      t.text :notes

      t.timestamps
    end
  end
end
