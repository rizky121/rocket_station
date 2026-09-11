# frozen_string_literal: true

module API
  module Asset
    class Equipment < Grape::API
      resource :equipment do
        desc 'Return list of equipment'
        get do
          equip = ::Asset::Equipment.where(user: current_user)
          present equip, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
