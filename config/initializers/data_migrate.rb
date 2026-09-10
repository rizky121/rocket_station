# frozen_string_literal: true

DataMigrate.configure do |config|
  db_config = Rails.application.config.database_configuration[Rails.env] || {}
  
  config.data_migrations_path = ['db/data_adjustment/']
  config.db_configuration = {
    host: db_config['host'] || '127.0.0.1',
    database: db_config['database'],
    adapter: db_config['adapter'] || 'postgresql',
    username: db_config['username'],
    password: db_config['password']
  }
  config.spec_name = 'primary'
end

# ActiveRecord::Base.dump_schema_after_migration
