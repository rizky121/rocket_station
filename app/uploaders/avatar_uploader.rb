# frozen_string_literal: true

class AvatarUploader < Shrine
  ACCEPTED_MIME_TYPES = %w[image/jpg image/jpeg image/png image/webp image/bmp].freeze

  plugin :validation_helpers
  plugin :pretty_location

  Attacher.derivatives_processor do |original|
    if file.metadata['mime_type'].include?('image')
      magick = ImageProcessing::MiniMagick.source(original)
      {
        large: magick.resize_to_limit!(800, 800),
        medium: magick.resize_to_limit!(500, 500),
        small: magick.resize_to_limit!(300, 300)
      }
    end
  end

  Attacher.validate do
    validate_mime_type AvatarUploader::ACCEPTED_MIME_TYPES
  end

  class Attacher
    def promote(*)
      create_derivatives || {}
      super
    end
  end
end
