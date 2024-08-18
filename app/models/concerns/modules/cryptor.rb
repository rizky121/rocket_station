# frozen_string_literal: true

# Base notif module
module Modules
  module Cryptor
    extend ActiveSupport::Concern

    included do
      class << self
        def cryptor
          secret_key_base = Rails.application.secrets.secret_key_base
          crypt           = ActiveSupport::MessageEncryptor.new(secret_key_base[0..31], secret_key_base)
          begin
            yield(crypt) if block_given?
            # To Encrypt: crypt.encrypt_and_sign(TOKEN)
            # To Decrypt: crypt.decrypt_and_verify(TOKEN)
          rescue StandardError
            ''
          end
        end
      end
    end
  end
end
