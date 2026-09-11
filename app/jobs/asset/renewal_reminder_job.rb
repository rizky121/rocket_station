# frozen_string_literal: true

module Asset
  class RenewalReminderJob < ApplicationJob
    queue_as :default

    def perform
      # Daily job that scans expiring subscriptions/warranties in asset_reminders
      reminders = Asset::Reminder.pending.where('remind_at <= ?', Time.current)

      reminders.find_each do |reminder|
        reminder.update!(status: :sent, notified_at: Time.current)
      end
    end
  end
end
