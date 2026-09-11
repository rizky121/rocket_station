# frozen_string_literal: true

module API
  module Asset
    class Vehicles < Grape::API
      resource :vehicles do
        desc 'Return list of vehicles'
        get do
          vehicles = current_user.asset_vehicles
          present vehicles, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
