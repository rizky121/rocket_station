module Middleware
  class HandleBadEncodingMiddleware
    SANITIZE_ENV_KEYS = %w[
      HTTP_ACCEPT
      HTTP_REFERER
      PATH_INFO
      REQUEST_URI
      REQUEST_PATH
      QUERY_STRING
    ].freeze

    def initialize(app)
      @app = app
    end

    def call(env)
      begin
        Rack::Utils.parse_nested_query(env['QUERY_STRING'].to_s)
        Rack::Utils.parse_nested_query(env['REQUEST_PATH'].to_s)
        validate_content_type(env)
        validate_endcoding(env)
        validate_mimetype(env['HTTP_ACCEPT'])
      rescue Rack::Utils::InvalidParameterError => e
        env['QUERY_STRING'] = ''
        env['REQUEST_PATH'] = '/'
        return parse_error_message(e)
      rescue ActionDispatch::Http::Parameters::ParseError => e
        env['QUERY_STRING'] = ''
        env['REQUEST_PATH'] = '/'
        return parse_error_message(e)
      rescue Mime::Type::InvalidMimeType => e
        env['HTTP_ACCEPT'] = '*/*'
        env['CONTENT_TYPE'] = nil
        env['QUERY_STRING'] = ''
        env['REQUEST_PATH'] = '/'
        return parse_error_message(e)
      end

      @app.call(env)
    end

    def validate_content_type(env)
      return true if env['CONTENT_TYPE'].nil?

      # exclude header lookup checker if content-type has multipart form-data
      condition1 = !env['CONTENT_TYPE'].include?("multipart/form-data\; ")
      validate_mimetype(env['CONTENT_TYPE']) if condition1
    end

    def validate_endcoding(env)
      return true if (SANITIZE_ENV_KEYS & env.keys).blank?

      SANITIZE_ENV_KEYS.each do |key|
        value = env[key].to_s
        valid = URI.decode_www_form_component(value).force_encoding('UTF-8').valid_encoding?
        # Don't accept requests with invalid byte sequence
      rescue StandardError => e
        return parse_error_message(e) unless valid
      end
    end

    def validate_mimetype(mime_type)
      return true if mime_type.blank?
      return true if mime_type.eql?('*/*')

      mime_types = mime_type.to_s.split(',')
      mime_types.each do |m_type|
        next if m_type.include?(';')

        Mime::Type.lookup(m_type.gsub(' ', ''))
      end
    end

    def parse_error_message(error)
      error_output = "There was a problem in the JSON you submitted: #{error}"

      [
        400,
        { 'Content-Type' => 'application/json' },
        [{ status: 400, error: error_output }.to_json]
      ]
    end
  end
end
