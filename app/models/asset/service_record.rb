# frozen_string_literal: true

module Asset
  class ServiceRecord < ApplicationRecord
    acts_as_paranoid
    has_paper_trail

    belongs_to :item, class_name: 'Asset::Item'

    monetize :cost_cents, with_model_currency: :currency, allow_nil: true

    include AttachmentUploader::Attachment(:documents)

    enum :service_type, { maintenance: 0, repair: 1, inspection: 2, upgrade: 3, cleaning: 4, calibration: 5, other: 6 }

    validates :serviced_at, presence: true
    validates :service_type, presence: true

    def currency
      'IDR'
    end

    def self.ransackable_attributes(_auth_object = nil)
      %w[cost_cents created_at deleted_at description documents_data id item_id mileage_km next_service_at notes
         service_provider service_type serviced_at updated_at]
    end
  end
end
