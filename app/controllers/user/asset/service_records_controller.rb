# frozen_string_literal: true

module User
  module Asset
    class ServiceRecordsController < BaseController
      def index
        @service_records = ::Asset::ServiceRecord.where(item_id: current_user.asset_items.select(:id))
      end
    end
  end
end
