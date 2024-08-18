# frozen_string_literal: true

class BannerUploader < Shrine
  ACCEPTED_MIME_TYPES = %w[image/jpg image/jpeg image/png image/webp image/bmp].freeze

  plugin :validation_helpers
  plugin :pretty_location

  Attacher.derivatives_processor do |original|
    if file.metadata['mime_type'].include?('image')
      magick = ImageProcessing::MiniMagick.source(original)
      {
        large: magick.resize_to_limit!(1400, 1400),
        medium: magick.resize_to_limit!(800, 800),
      }
    end
  end

  Attacher.validate do
    validate_mime_type BannerUploader::ACCEPTED_MIME_TYPES
  end

  class Attacher
    def promote(*)
      create_derivatives || {}
      super
    end
  end
end
