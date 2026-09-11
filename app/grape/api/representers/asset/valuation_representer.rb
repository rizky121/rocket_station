# frozen_string_literal: true

module API
  module Representers
    module Asset
      class ValuationRepresenter < Grape::Entity
        expose :id
        expose :item_id
        expose :amount_cents
        expose :valuation_method
        expose :valued_at
        expose :notes
        expose :created_at
        expose :updated_at
      end
    end
  end
end
