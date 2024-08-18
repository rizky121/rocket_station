# frozen_string_literal: true

require 'seed_decorator'

[Rails.env].each do |seed|
  seed_file = "#{Rails.root}/db/seeds/#{seed}.rb"
  next unless File.exist?(seed_file)

  puts "*** Loading #{seed} seed data"
  require seed_file
  puts "*** #{seed} seed data Loaded"
end
