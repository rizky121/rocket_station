# frozen_string_literal: true

class ResourceUploader < Shrine
  ACCEPTED_MIME_TYPES = %w[webp bmp jpeg png pdf doc docx xls xlsx pptx mp3 mp4 mkv].freeze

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
    validate_extension_inclusion ResourceUploader::ACCEPTED_MIME_TYPES
  end
end
