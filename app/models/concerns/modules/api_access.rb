# frozen_string_literal: true

module Modules
  module ApiAccess
    extend ActiveSupport::Concern

    included do
      attr_accessor :max_api_token

      before_create :generate_access_token

      # serialize :api_auth, Array

      def generate_access_token
        self.access_token = SecureRandom.hex(16)
        skip_validation
      end

      def generate_api_auth
        new_token = {
          token: self.class.cryptor { |crypt| crypt.encrypt_and_sign(access_token) },
          expired_at: Date.tomorrow.beginning_of_day
        }

        api_auth << new_token
        clear_expired_token
        skip_validation
        save(validate: false)

        # Return latest api_token data
        new_token
      end

      def verified_api_token?(token = nil)
        return false if token.blank?

        token_data      = api_auth.select { |auth| auth[:token].eql?(token) }.first
        decrypted_token = self.class.cryptor { |crypt| crypt.decrypt_and_verify(token) }
        token_data.present? && decrypted_token.eql?(access_token) && token_data[:expired_at] > DateTime.now
      end

      def clear_expired_token
        api_auths = api_auth.dup
        api_auths.each do |auth|
          api_auths.remove_index(auth) if auth[:expired_at] < DateTime.now
        end

        api_auths.shift if api_auth.count > max_num_api_token
        self.api_auth = api_auths
        skip_validation

        save(validate: false)
      end

      def skip_validation
        # self.skip_email_validation = true
        self.not_track_version = true if respond_to?(:versions)
      end

      def max_num_api_token
        max_api_token || 3
      end
    end
  end
end
