# frozen_string_literal: true

module API
  module Asset
    class RealEstates < Grape::API
      resource :real_estates do
        desc 'Return list of real estates'
        get do
          estates = current_user.asset_real_estates
          present estates, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
