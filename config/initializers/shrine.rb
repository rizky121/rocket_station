# frozen_string_literal: true

require 'shrine'
require 'shrine/storage/file_system'
# require 'shrine/storage/s3'

storage_options = {
  cache: Shrine::Storage::FileSystem.new('public', prefix: 'uploads/cache'),
  store: Shrine::Storage::FileSystem.new('public', prefix: 'uploads')
}

Shrine.storages = storage_options

Shrine.plugin :activerecord           # loads Active Record integration
Shrine.plugin :cached_attachment_data # enables retaining cached file across form redisplays
Shrine.plugin :derivatives
Shrine.plugin :restore_cached_data    # extracts metadata for assigned cached files
Shrine.plugin :determine_mime_type
Shrine.plugin :data_uri
Shrine.plugin :remove_attachment
Shrine.plugin :tempfile
