# frozen_string_literal: true

server '143.198.221.203', user: 'deploy', roles: %w[app db web]

set :branch, 'main'
set :deploy_to, '/home/deploy/rocket_station'
set :rails_env, :production
set :ssh_options, {
  forward_agent: true,
  auth_methods: %w[publickey],
  user: 'deploy'
}
set :stage, :production
