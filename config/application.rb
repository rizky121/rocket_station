# frozen_string_literal: true

require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

Dir.glob('./lib/custom_middlewares/**/*.rb').each do |file|
  require file
end

module RocketStation
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # auto load libraries
    config.autoload_paths += %W[#{config.root}/config/routes/]
    config.autoload_paths += %W[#{config.root}/lib/]
    config.autoload_paths += %W[#{config.root}/grape/api]
    config.factory_bot.definition_file_paths = %W[#{config.root}/spec/factories]
    config.time_zone = 'Jakarta'
    config.active_job.queue_adapter = :sidekiq
    # config.active_record.yaml_column_permitted_classes = [
    #   ActiveSupport::HashWithIndifferentAccess,
    #   ActiveSupport::TimeWithZone,
    #   ActiveSupport::TimeZone,
    #   Net::HTTPTooManyRequests,
    #   Net::HTTPUnauthorized,
    #   Net::HTTPBadRequest,
    #   Net::HTTPNotFound,
    #   Net::HTTPCreated,
    #   BigDecimal,
    #   Symbol,
    #   Time
    # ]

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
