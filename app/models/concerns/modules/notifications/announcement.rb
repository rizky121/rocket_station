# frozen_string_literal: true

module Modules
  module Notifications
    module Announcement
      extend ActiveSupport::Concern
      include Modules::Notifiable

      included do
        after_save :set_notification_scheduler
      end

      # Begin::Methods to send notifications

      def set_notification_scheduler
        return set_scheduler if is_publish? && bg_job_id.blank?

        job = Sidekiq::ScheduledSet.new.find_job(bg_job_id)
        return if job.blank?

        # delete job if job exist and is_publish is false
        job.delete and return unless is_publish?

        job_date = job.at.in_time_zone
        return if published_date.eql?(job_date)

        # reschedule job
        reschedule_job(job)
      end

      def set_scheduler
        job = AnnouncementWorker.perform_at(published_date, id)

        self.bg_job_id = job
        save
      end

      def reschedule_job(job)
        job.reschedule(published_date)
        self.bg_job_id = job.jid
        save
      end

      def notify_announcement
        options = {
          sender: admin,
          notif_type: Notification.notif_types[:announcement],
          blast_type: Notification.blast_types[:entire_users],
          message_system_lang: I18n.t('notifications.announcement.created', locale: ::SystemSetting.language['code']),
          message_config_lang: I18n.t('notifications.announcement.created', locale: ::SystemSetting.language['code'])
        }

        notification = add_notification(options)

        [admin_receivers, user_receivers, guest_receivers].each do |receivers|
          receivers.each do |receiver|
            language_code = receiver[:language_code] || ::SystemSetting.language['code']
            NotificationMailer.announcement_notification(notification.id, receiver, language_code).deliver
          rescue StandardError => e
            puts '==================================='
            puts e
            puts '==================================='
          end
        end
      end

      # End::Methods to send notifications

      # Begin::Method to get receivers

      def admin_receivers
        receivers = Admin.enable_email_notification
        return [] if receivers.blank?

        receivers.map { |admin| { name: admin.name, email: admin.email } }
      end

      def user_receivers
        receivers = User.enable_email_notification
        return [] if receivers.blank?

        receivers.map { |user| { name: user.name, email: user.email, language_code: user.language.code } }
      end

      def guest_receivers
        receivers = Guest.all
        return [] if receivers.blank?

        receivers.map { |guest| { name: guest.name, email: guest.email } }
      end

      # End::Method to get receivers
    end
  end
end
