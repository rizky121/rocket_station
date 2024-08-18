# frozen_string_literal: true

# Base notif module
module Modules
  module Notifiable
    extend ActiveSupport::Concern

    included do
      has_many :notifications, as: :notifiable, dependent: :destroy
      has_many :receivers, as: :receiver
      has_many :senders, as: :sender
    end

    # notif_options = {
    #   notifiable # => Notif object
    #   sender     # => Notif sender
    #   receiver   # => Notif sender
    #   message    # => Notif message
    # }
    def add_notification(notif_options = {})
      return if notif_options.blank?

      notifable    = self
      notification = notifable.notifications.build(notif_options)
      notification.save if notification.valid?
      notification
    end
  end
end
