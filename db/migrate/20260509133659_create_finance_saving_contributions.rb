class CreateFinanceSavingContributions < ActiveRecord::Migration[8.1]
  def change
    create_table :finance_saving_contributions, id: :uuid do |t|
      t.references :saving, null: false, foreign_key: { to_table: :finance_savings }, type: :uuid
      t.decimal :amount_cents, precision: 15, scale: 2
      t.date :contributed_at
      t.text :notes

      t.timestamps
    end
  end
end
