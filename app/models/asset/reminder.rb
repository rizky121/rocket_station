# == Schema Information
#
# Table name: asset_reminders
#
#  id            :integer          not null, primary key
#  item_id       :integer          not null
#  reminder_type :integer          not null
#  label         :string
#  remind_at     :datetime         not null
#  status        :integer          default(0), not null
#  notified_at   :datetime
#  snooze_until  :datetime
#  recurrence    :integer          default(0), not null
#  notes         :text
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#

# frozen_string_literal: true

module Asset
  class Reminder < ApplicationRecord
    include AASM

    belongs_to :item, class_name: 'Asset::Item'

    enum :reminder_type, { renewal: 0, service: 1, expiration: 2, custom: 3 }
    enum :status, { pending: 0, sent: 1, dismissed: 2, snoozed: 3 }
    enum :recurrence, { none_recurrence: 0, daily: 1, weekly: 2, monthly: 3, yearly: 4 }, prefix: true

    aasm column: :status, enum: true do
      state :pending, initial: true
      state :sent
      state :dismissed
      state :snoozed

      event :send_notification do
        transitions from: %i[pending snoozed], to: :sent
      end

      event :dismiss do
        transitions from: %i[pending snoozed], to: :dismissed
      end

      event :snooze do
        transitions from: %i[pending snoozed], to: :snoozed
      end

      event :reset do
        transitions from: :snoozed, to: :pending
      end
    end

    def self.ransackable_attributes(_auth_object = nil)
      %w[created_at id item_id label notes notified_at recurrence remind_at reminder_type snooze_until status
         updated_at]
    end
  end
end
