# frozen_string_literal: true

module API
  module Representers
    module Asset
      class ReminderRepresenter < Grape::Entity
        expose :id
        expose :item_id
        expose :reminder_type
        expose :label
        expose :remind_at
        expose :status
        expose :notified_at
        expose :snooze_until
        expose :recurrence
        expose :notes
        expose :created_at
        expose :updated_at
      end
    end
  end
end
