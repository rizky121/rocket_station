# == Schema Information
#
# Table name: asset_items
#
#  id                   :integer          not null, primary key
#  user_id              :integer          not null
#  type                 :string           not null
#  asset_class          :integer          not null
#  name                 :string           not null
#  description          :text
#  external_url         :string
#  notes                :text
#  provider             :string
#  status               :integer          default(0), not null
#  acquired_at          :date
#  purchase_price_cents :decimal(15, )
#  current_value_cents  :decimal(15, )
#  cover_image_data     :text
#  documents_data       :text
#  metadata             :json             default("{}")
#  deleted_at           :datetime
#  billing_cycle        :integer
#  billing_amount_cents :decimal(15, )
#  next_billing_at      :date
#  expires_at           :date
#  license_key          :string
#  seat_count           :integer
#  brand                :string
#  model_name           :string
#  manufacture_year     :integer
#  serial_number        :string
#  condition            :integer
#  physical_location    :string
#  warranty_expires_at  :date
#  last_service_at      :date
#  next_service_at      :date
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#

# frozen_string_literal: true

module Asset
  class Subscription < Item
    validates :billing_amount_cents, presence: true
    validates :next_billing_at, presence: true
  end
end
