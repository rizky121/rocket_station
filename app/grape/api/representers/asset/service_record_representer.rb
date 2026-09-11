# frozen_string_literal: true

module API
  module Representers
    module Asset
      class ServiceRecordRepresenter < Grape::Entity
        expose :id
        expose :item_id
        expose :service_type
        expose :serviced_at
        expose :service_provider
        expose :cost_cents
        expose :description
        expose :next_service_at
        expose :mileage_km
        expose :notes
        expose :created_at
        expose :updated_at
      end
    end
  end
end
