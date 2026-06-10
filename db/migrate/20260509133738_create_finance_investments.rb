class CreateFinanceInvestments < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_investments, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :investment_type
      t.string :platform
      t.decimal :initial_amount_cents, precision: 15, scale: 2
      t.decimal :current_value_cents, precision: 15, scale: 2
      t.decimal :quantity, precision: 20, scale: 6
      t.decimal :average_price_cents, precision: 15, scale: 6
      t.date :started_at
      t.text :notes
      t.jsonb :metadata
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_investments, :deleted_at
  end
end
