# frozen_string_literal: true

class User::ProfilesController < User::BaseController
  before_action :data_collection, only: %i[show edit]

  def show
    @form_data = form_data.merge({ title: 'User Profile' })
  end

  def edit
    @form_data = form_data.merge({ title: 'Edit Profile' })
  end

  def update
    current_user.update(user_params)
    flash[:notice] = 'Profile successfully updated'
    redirect_to previous_url
  end

  def set_visibility
    current_user.set_visibility(params[:visibility])
    redirect_to previous_url
  end

  def custom_visibility
    redirect_to previous_url
  end

  def change_password
    if current_user.valid_password?(user_params[:password])
      current_user.update(user_params)
    else
      flash[:alert] = 'Invalid current password'
    end

    redirect_to previous_url
  end

  private

  def data_collection
    @user = action_name.eql?('show') ? User.find(params[:user_id]) : current_user
    @folders = @user.folders.where(workspace_id: current_workspace.id)
    @tasks = @user.tasks.where(workspace_id: current_workspace.id)

    @selected_country = @user.country || SystemSetting.country
    @countries = build_select_options(Country.order_by_name_asc)
    @states = build_select_options(@selected_country.states.order_by_name_asc)
    @cities = build_select_options(@user&.state&.cities)
  end

  def form_data
    {
      user: @user, folders: @folders, tasks: @tasks,
      countries: @countries, states: @states, cities: @cities
    }
  end

  def user_params
    params.require(:user).permit(
      :first_name, :last_name, :gender, :date_of_birth, :status, :about,
      :avatar, :banner, :email, :contact_no,
      :postcode, :address, :city_id, :state_id, :country_id,
      :password, :new_password, :password_confirmation,
      preferences: {}
    )
  end
end
