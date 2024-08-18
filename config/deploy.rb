# frozen_string_literal: true

# config valid for current version and patch releases of Capistrano
lock '~> 3.17.1'

set :rbenv_type, :user
set :rbenv_ruby_version, '3.2.2'

set :application, 'rocket_station'
# set :repo_url, 'git@bitbucket.org:rizky-121/agile_project_management.git'
set :user, 'deploy'
set :pty, true
set :tmp_dir, '/home/deploy/tmp'

set :linked_files, fetch(:linked_files, []).push('config/database.yml', 'config/secrets.yml', 'config/puma.rb')

set :linked_dirs, fetch(:linked_dirs, []).push(
  'log', 'tmp/cache', 'tmp/pids', 'tmp/sockets', 'vendor/bundle',
  'public/uploads', 'public/system', 'public/assets', 'public/packs', 'storage',
  'config/locales', 'lib/custom_commads'
)

set :keep_releases, 4

namespace :deploy do
  desc '======== Restart puma, nginx ========'
  task :restart do
    on roles :app do
      # execute(:sudo, :service, "puma restart")
      # execute(:sudo, :service, "nginx restart")
      # execute(:sudo, :service, "sidekiq restart")
    end
  end
end

# before 'deploy:assets:precompile', 'deploy:clobber_assets'

after 'deploy:finishing', 'deploy:restart'
after 'deploy:publishing', 'deploy:restart'
