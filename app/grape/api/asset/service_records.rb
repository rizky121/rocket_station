# frozen_string_literal: true

module API
  module Asset
    class ServiceRecords < Grape::API
      resource :service_records do
        desc 'Return list of service records'
        get do
          records = ::Asset::ServiceRecord.where(item_id: current_user.asset_items.select(:id))
          present records, with: API::Representers::Asset::ServiceRecordRepresenter
        end
      end
    end
  end
end
