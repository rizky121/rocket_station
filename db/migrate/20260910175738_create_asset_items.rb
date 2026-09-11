class CreateAssetItems < ActiveRecord::Migration[8.1]
  def change
    create_table :asset_items do |t|
      t.references :user, null: false, foreign_key: true
      t.string :type, null: false, index: true
      t.integer :asset_class, null: false
      t.string :name, null: false
      t.text :description
      t.string :external_url
      t.text :notes
      t.string :provider
      t.integer :status, null: false, default: 0
      t.date :acquired_at
      t.decimal :purchase_price_cents, precision: 15, scale: 0
      t.decimal :current_value_cents, precision: 15, scale: 0
      t.text :cover_image_data
      t.text :documents_data
      t.json :metadata, default: {}
      t.datetime :deleted_at, index: true

      # Digital-specific
      t.integer :billing_cycle
      t.decimal :billing_amount_cents, precision: 15, scale: 0
      t.date :next_billing_at
      t.date :expires_at
      t.string :license_key
      t.integer :seat_count

      # Physical-specific
      t.string :brand
      t.string :model_name
      t.integer :manufacture_year
      t.string :serial_number
      t.integer :condition
      t.string :physical_location
      t.date :warranty_expires_at
      t.date :last_service_at
      t.date :next_service_at

      t.timestamps
    end
  end
end
