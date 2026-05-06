# frozen_string_literal: true

require 'yaml'

Rails.application.configure do
  config_file            = Rails.root.join('config/rbox_api.yml').to_s
  config.rbox_api_config = { prefix: 'api', versions: %w[v1] }
  config.rbox_api_config = YAML.safe_load_file(config_file).with_indifferent_access if ::File.exist?(config_file)

  config.rbox_api_prefix   = config.rbox_api_config[:prefix]
  config.rbox_api_versions = config.rbox_api_config[:versions]
end
