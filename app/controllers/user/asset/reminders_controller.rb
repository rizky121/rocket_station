# frozen_string_literal: true

module User
  module Asset
    class RemindersController < BaseController
      def index
        @reminders = current_user.asset_reminders
      end
    end
  end
end
