# frozen_string_literal: true

module API
  module Asset
    class Subscriptions < Grape::API
      resource :subscriptions do
        desc 'Return list of subscriptions'
        get do
          subscriptions = current_user.asset_subscriptions
          present subscriptions, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
