class CreateAssetServiceRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :asset_service_records do |t|
      t.references :item, null: false, foreign_key: { to_table: :asset_items }
      t.integer :service_type, null: false, default: 0
      t.date :serviced_at, null: false
      t.string :service_provider
      t.decimal :cost_cents, precision: 15, scale: 0
      t.text :description
      t.text :documents_data
      t.date :next_service_at
      t.integer :mileage_km
      t.text :notes
      t.datetime :deleted_at, index: true

      t.timestamps
    end
  end
end
