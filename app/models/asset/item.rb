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
  class Item < ApplicationRecord
    self.table_name = 'asset_items'

    acts_as_paranoid
    has_paper_trail

    belongs_to :user

    monetize :purchase_price_cents, with_model_currency: :currency, allow_nil: true
    monetize :current_value_cents, with_model_currency: :currency, allow_nil: true
    monetize :billing_amount_cents, with_model_currency: :currency, allow_nil: true

    include AvatarUploader::Attachment(:cover_image)
    include AttachmentUploader::Attachment(:documents)

    enum :asset_class, { digital: 0, physical: 1 }
    enum :status, { active: 0, inactive: 1, expired: 2, disposed: 3, sold: 4 }
    enum :billing_cycle, { monthly: 0, quarterly: 1, semi_annual: 2, annual: 3, lifetime: 4, one_time: 5 }
    enum :condition, { new_condition: 0, excellent: 1, good: 2, fair: 3, poor: 4 }, prefix: true

    def currency
      'IDR'
    end
  end
end
