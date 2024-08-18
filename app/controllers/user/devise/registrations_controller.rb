# frozen_string_literal: true

class User::Devise::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [:create]
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    super do |resource|
      data_collection(resource)
    end
  end

  # POST /resource
  def create
    super do |resource|
      data_collection(resource)
    end
    flash[:alert] = resource.errors.full_messages if resource.errors.present?
  end

  # GET /resource/edit
  # def edit
  #   super
  # end

  # PUT /resource
  # def update
  #   super
  # end

  # DELETE /resource
  # def destroy
  #   super
  # end

  # GET /resource/cancel
  # Forces the session data which is usually expired after sign
  # in to be expired now. This is useful if the user wants to
  # cancel oauth signing in/up in the middle of the process,
  # removing all OAuth session data.
  # def cancel
  #   super
  # end

  protected

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: %i[
        first_name last_name user_type
        address postcode country_id state_id city_id
      ]
    )
  end

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_account_update_params
  #   devise_parameter_sanitizer.permit(:account_update, keys: [:attribute])
  # end

  # The path used after sign up.
  # def after_sign_up_path_for(resource)
  #   super(resource)
  # end

  # The path used after sign up for inactive accounts.
  # def after_inactive_sign_up_path_for(resource)
  #   super(resource)
  # end

  def data_collection(resource)
    @selected_country = resource.country || SystemSetting.country

    @countries = build_select_options(Country.order_by_name_asc)
    @states    = build_select_options(@selected_country.states.order_by_name_asc)
    @cities    = build_select_options(resource&.state&.cities)
  end
end
