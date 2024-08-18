# frozen_string_literal: true

seed_files = Dir.glob("#{Rails.root}/db/seeds/models/*.rb").sort

seed_files.each do |seed_file|
  next unless File.exist?(seed_file)

  seed_name = seed_file.split('/').last.gsub('.rb', '').titleize
  puts "==> Loading #{seed_name} data"
  require seed_file
  puts "==> #{seed_name} data Loaded"
end
