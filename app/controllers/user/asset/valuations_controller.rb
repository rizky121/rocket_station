# frozen_string_literal: true

module User
  module Asset
    class ValuationsController < BaseController
      def index
        @valuations = ::Asset::Valuation.where(item_id: current_user.asset_items.select(:id))
      end
    end
  end
end
