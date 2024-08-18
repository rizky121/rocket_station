# frozen_string_literal: true

seed_names = %w[
  001_country 002_state 003_city
  004_user 005_workspace 006_folder
  007_standup 008_report 009_documentation
]

seed_files = seed_names.map do |seed_name|
  Dir.glob("#{Rails.root}/db/seeds/models/#{seed_name}.rb").last.to_s
end

seed_files.each do |seed_file|
  next unless File.exist?(seed_file)

  seed_name = seed_file.split('/').last.gsub('.rb', '').titleize
  puts "\n====> Loading #{seed_name} data"
  SeedDecorator.load_seed(seed_name)
  require seed_file
  SeedDecorator.seed_loaded(seed_name)
end
