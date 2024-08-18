# frozen_string_literal: true

DataMigrate.configure do |config|
  db_config = Rails.application.config.database_configuration[Rails.env]

  config.data_migrations_path = ['db/migrate/data_adjustment/']
  config.db_configuration = {
    host: '127.0.0.1',
    database: db_config['database'],
    adapter: db_config['adapter'],
    username: db_config['username'],
    password: db_config['password']
  }
  config.spec_name = 'primary'
end

# ActiveRecord::Base.dump_schema_after_migration
