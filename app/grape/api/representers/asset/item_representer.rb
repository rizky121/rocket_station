# frozen_string_literal: true

module API
  module Representers
    module Asset
      class ItemRepresenter < Grape::Entity
        expose :id
        expose :type
        expose :asset_class
        expose :name
        expose :description
        expose :status
        expose :acquired_at
        expose :purchase_price_cents
        expose :current_value_cents
        expose :created_at
        expose :updated_at
      end
    end
  end
end
