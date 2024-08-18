# frozen_string_literal: true

class AttachmentUploader < Shrine
  ACCEPTED_MIME_TYPES = %w[webp bmp jpg jpeg png pdf doc docx xls xlsx pptx].freeze

  plugin :validation_helpers
  plugin :pretty_location
  Attacher.derivatives_processor do |original|
    file_extension = file.metadata['mime_type'].split('/')[1]
    file.metadata['filename'] = "#{SecureRandom.hex(6)}.#{file_extension}"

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
    validate_extension_inclusion AttachmentUploader::ACCEPTED_MIME_TYPES
  end
end
