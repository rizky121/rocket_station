# frozen_string_literal: true

module API
  module Asset
    class DigitalLicenses < Grape::API
      resource :digital_licenses do
        desc 'Return list of digital licenses'
        get do
          licenses = current_user.asset_licenses
          present licenses, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
