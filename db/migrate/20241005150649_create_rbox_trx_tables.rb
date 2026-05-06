class CreateRboxTrxTables < ActiveRecord::Migration[7.0]
  def change
    create_table :rbox_trx_wallets do |t|
      t.string     :number
      t.datetime   :deleted_at
      t.string     :type
      t.references :holder, index: true, polymorphic: true
      t.references :issuer, index: true, polymorphic: true

      t.timestamps
    end

    create_table :rbox_trx_accounts do |t|
      t.string     :name
      t.text       :description
      t.string     :state
      t.string     :currency_name
      t.boolean    :limited_time
      t.datetime   :should_expire_at
      t.datetime   :active_at
      t.datetime   :expired_at
      t.datetime   :frozen_at
      t.datetime   :inactive_at
      t.datetime   :last_amount_changed_at
      t.integer    :entries_count
      t.boolean    :contra, default: false
      t.integer    :flags, array: true, null: false, default: []
      t.datetime   :deleted_at
      t.string     :type
      t.references :wallet, index: true
      t.references :currency, index: true

      t.timestamps
    end

    create_table :rbox_trx_amounts do |t|
      t.decimal    :amount, precision: 15, scale: 2
      t.datetime   :deleted_at
      t.string     :type
      t.references :account, index: true
      t.references :entry, index: true

      t.timestamps
    end

    create_table :rbox_trx_entries do |t|
      t.string     :currency_name
      t.string     :hash_number
      t.string     :description
      t.date       :date
      t.string     :state
      t.integer    :amounts_count
      t.datetime   :deleted_at
      t.string     :type
      t.references :reference, index: true, polymorphic: true
      t.references :currency, index: true

      t.timestamps
    end

    create_table :rbox_trx_issuers do |t|
      t.string   :name
      t.datetime :deleted_at

      t.timestamps
    end

    create_table :rbox_trx_currencies do |t|
      t.string     :name
      t.string     :symbol
      t.datetime   :deleted_at
      t.references :issuer, polymorphic: true, index: true

      t.timestamps
    end
  end
end
