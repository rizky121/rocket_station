# frozen_string_literal: true

module API
  module Asset
    class Reminders < Grape::API
      resource :reminders do
        desc 'Return list of reminders'
        get do
          reminders = current_user.asset_reminders
          present reminders, with: API::Representers::Asset::ReminderRepresenter
        end
      end
    end
  end
end
