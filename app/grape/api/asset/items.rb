# frozen_string_literal: true

module API
  module Asset
    class Items < Grape::API
      resource :items do
        desc 'Return list of asset items'
        get do
          items = current_user.asset_items
          present items, with: API::Representers::Asset::ItemRepresenter
        end

        desc 'Return a specific asset item'
        params do
          requires :id, type: Integer, desc: 'Item ID'
        end
        route_param :id do
          get do
            item = current_user.asset_items.find(params[:id])
            present item, with: API::Representers::Asset::ItemRepresenter
          end
        end
      end
    end
  end
end
