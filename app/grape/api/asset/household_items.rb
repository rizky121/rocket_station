# frozen_string_literal: true

module API
  module Asset
    class HouseholdItems < Grape::API
      resource :household_items do
        desc 'Return list of household items'
        get do
          items = ::Asset::HouseholdItem.where(user: current_user)
          present items, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
