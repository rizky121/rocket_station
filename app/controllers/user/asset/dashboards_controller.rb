# frozen_string_literal: true

module User
  module Asset
    class DashboardsController < BaseController
      def index
        @asset_items = current_user.asset_items
      end
    end
  end
end
