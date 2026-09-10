# frozen_string_literal: false

module Modules
  module Notifications
    module SystemSetting
      extend ActiveSupport::Concern
      include Modules::Notifiable

      # Begin::Methods to send notifications

      def notify_sytem_setting_update
        notification_options = build_notification_options('update')
        notification         = add_notification(notification_options)
        admin_receivers.each do |admin|
          NotificationMailer.system_setting_update(notification.id, admin).deliver
        rescue StandardError => e
          puts '==================================='
          puts e
          puts '==================================='
        end
      end

      def notify_export_done(export_type = '', file_name = '', receiver = nil)
        return if receiver.blank? || !%w[direct background].include?(export_type.to_s)

        notification_options = build_notification_options("export_#{export_type}", :personal, receiver)
        notification_options[:message_system_lang].gsub!('{file_name}', file_name)
        notification_options[:message_config_lang].gsub!('{file_name}', file_name)

        add_notification(notification_options)
      end

      # End::Methods to send notifications

      # Begin::Method to get receivers

      def admin_receivers
        Admin.enable_email_notification
             .map { |admin| { email: admin.email, name: admin.name } }
      end

      # End::Method to get receivers

      def build_notification_options(message_code = nil, blast_type = :admins, receiver = nil)
        return {} if message_code.blank? || blast_type.blank?

        {
          notif_type: Notification.notif_types[:system_setting],
          blast_type: Notification.blast_types[blast_type],
          message_system_lang: I18n.t("notifications.system_setting.#{message_code}",
                                      locale: ::SystemSetting.language['code']),
          message_config_lang: I18n.t("notifications.system_setting.#{message_code}",
                                      locale: ::SystemSetting.language['code']),
          receiver: receiver
        }
      end
    end
  end
end
