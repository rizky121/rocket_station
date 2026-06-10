class CreateFinanceAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_accounts, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :account_type
      t.decimal :initial_balance_cents, precision: 15, scale: 2
      t.string :color
      t.string :icon
      t.text :notes
      t.boolean :is_default, default: false
      t.integer :status, default: 0
      t.datetime :deleted_at

      t.timestamps
    end
    add_index :finance_accounts, :deleted_at
  end
end
