# frozen_string_literal: true

module Modules
  module ErrorsHandlers
    extend ActiveSupport::Concern

    included do
      # Handling error record not found
      rescue_from ActiveRecord::RecordNotFound do |exception|
        logger.error exception.message
        respond_to do |format|
          format.html do
            render file: "#{Rails.root}/public/404.html", layout: false, status: 404,
                   alert: t('flashes.alerts.not_found_record')
          end
          format.json do
            render json: { message: t('flashes.alerts.not_found_record') },
                   status: 404
          end
        end
      end

      # Handling argument error
      rescue_from ArgumentError do |exception|
        logger.error exception.message
        respond_to do |format|
          format.html do
            render file: "#{Rails.root}/public/422.html", layout: false, status: 422,
                   alert: exception.message
          end
          format.any  { render json: { message: exception.message }, status: 422 }
        end
      end

      # Handling error no route match
      rescue_from ActionController::RoutingError do |_exception|
        logger.error 'Routing error occurred'
        respond_to do |format|
          format.html do
            render file: "#{Rails.root}/public/404.html", layout: false, status: 404,
                   alert: t('flashes.alerts.not_found_page')
          end
          format.any do
            render json: { message: t('flashes.alerts.not_found_page') },
                   status: 404
          end
        end
      end

      # Handling error missing template
      rescue_from ActionView::MissingTemplate do |exception|
        logger.error exception.message
        render file: "#{Rails.root}/public/404.html", layout: false, status: 404,
               alert: t('flashes.alerts.not_found_page')
      end

      # Handling error missing parameters
      rescue_from ActionController::ParameterMissing do |exception|
        logger.error exception.message
        render file: "#{Rails.root}/public/422.html", layout: false, status: 422,
               alert: exception.capitalize
      end

      # Handling error invalid authenticity token
      rescue_from ActionController::InvalidAuthenticityToken do |exception|
        logger.error exception.message
        respond_to do |format|
          format.html do
            render file: "#{Rails.root}/public/422.html", layout: false, status: 422,
                   alert: t('flashes.alerts.something_went_wrong')
          end
          format.any  { render json: { message: exception.message }, status: 422 }
        end
      end

      # Handling error unknown format request
      rescue_from ActionController::UnknownFormat do |exception|
        logger.error exception.message
        respond_to do |format|
          format.html do
            render file: "#{Rails.root}/public/422.html", layout: false, status: 422,
                   alert: t('flashes.alerts.something_went_wrong')
          end
          format.any { render json: { message: exception.message }, status: 422 }
        end
      end

      # Handling error unknown format parameter request
      rescue_from ActionDispatch::Http::Parameters::ParseError do |exception|
        logger.error exception.message
        render file: "#{Rails.root}/public/404.html", layout: false, status: 404,
               alert: t('flashes.alerts.not_found_page')
      end
    end
  end
end
