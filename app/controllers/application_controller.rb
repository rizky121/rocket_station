# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include ApplicationHelper
  include Modules::ErrorsHandlers unless Rails.env.development?
  # include Modules::Workspacers

  before_action :skip_devise_controller, if: :devise_controller?
  before_action :set_locale

  layout :set_layout

  helper_method :default_root_path
  helper_method :system_setting
  helper_method :launcher_controller?

  def set_layout
    return 'devise_layout' if devise_controller? && !user_signed_in?
    return 'user_layout' if user_signed_in?

    'application'
  end

  def set_locale
    default_locale = SystemSetting.language[:code] || 'en'
    I18n.locale = session[:locale] || default_locale
  rescue StandardError
    I18n.locale = default_locale
    # Pagy::I18n.load({ locale: I18n.locale.to_s, filepath: "config/locales/pagy/#{I18n.locale}.yml" })
  end

  def previous_url(object = nil, is_default = false)
    back_url   = request.referrer
    object   ||= model if defined?(model)

    if back_url.eql?(request.original_url) || back_url.blank? || is_default
      return polymorphic_url([current_controller_path]) if object.present?

      # return polymorphic_url([object]) if object.present?

      default_root_path
    else
      back_url
    end
  end

  def default_root_path
    _resource = request.path.split('/')[1].try(:singularize).try(:to_sym)
    return user_dashboard_path if user_signed_in?

    root_path
  end

  def skip_devise_controller
    redirect_to default_root_path if !params[:action].eql?('destroy') && user_signed_in?
  end

  def current_controller_path
    return @current_controller_path unless @current_controller_path.blank?

    splited_class_name = self.class.name.to_s.split('::')
    splited_class_name = [splited_class_name.shift]
    @current_controller_path = splited_class_name.join('_').underscore&.to_sym
    # @current_controller_path = splited_class_name.join('_').to_s.underscore&.gsub('_controller', '')&.to_sym
    return nil if @current_controller_path.blank?

    @current_controller_path
  end

  def error404
    raise ActionController::RoutingError.new(params[:path], t('controllers.alerts.not_found_page'))
  end

  def system_setting
    @system_setting ||= SystemSetting
  end

  def notifications
    respond_to do |format|
      format.js { render 'shared/global/notifications/index' }
      format.any { redirect_to default_root_path }
    end
  end

  def launcher_controller?
    %w[dashboard standups reports].include?(controller_name)
  end
end
