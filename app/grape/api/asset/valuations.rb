# frozen_string_literal: true

module API
  module Asset
    class Valuations < Grape::API
      resource :valuations do
        desc 'Return list of valuations'
        get do
          valuations = ::Asset::Valuation.where(item_id: current_user.asset_items.select(:id))
          present valuations, with: API::Representers::Asset::ValuationRepresenter
        end
      end
    end
  end
end
