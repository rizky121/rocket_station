# frozen_string_literal: true

# This notification module used for model Admin and User
module Modules
  module Notifications
    module UserProfile
      extend ActiveSupport::Concern
      include Modules::Notifiable

      # Begin::Methods to send notifications

      def notify_profile_update
        notification_options = build_notification_options('profile_update')
        notification         = add_notification(notification_options)
        return unless receiver_account.present?

        begin
          language_code = receiver_account[:language_code] || ::SystemSetting.language['code']
          NotificationMailer.user_profile_update(notification.id, receiver_account, language_code).deliver
        rescue StandardError => e
          puts '==================================='
          puts e
          puts '==================================='
        end
      end

      def notify_password_reset
        notification_options = build_notification_options('password_reset')
        notification         = add_notification(notification_options)
        return unless receiver_account.present?

        begin
          language_code = receiver_account[:language_code] || ::SystemSetting.language['code']
          NotificationMailer.user_profile_password_reset(notification.id, receiver_account, language_code).deliver
        rescue StandardError => e
          puts '==================================='
          puts e
          puts '==================================='
        end
      end

      # End::Methods to send notifications

      # Begin::Method to get receivers

      def receiver_account
        return nil unless enable_email_notification?

        { email: email, name: name, language_code: try(:language).try(:code) }
      end

      # End::Method to get receivers

      def build_notification_options(message_code = nil)
        return {} if message_code.blank?

        system_lang = ::SystemSetting.language['code']
        config_lang = if instance_of? User
                        language.code
                      else
                        system_lang
                      end

        {
          notif_type: Notification.notif_types[:info],
          blast_type: Notification.blast_types[:personal],
          message_system_lang: I18n.t("notifications.user_profile.#{message_code}", locale: system_lang),
          message_config_lang: I18n.t("notifications.user_profile.#{message_code}", locale: config_lang),
          receiver: self
        }
      end
    end
  end
end
