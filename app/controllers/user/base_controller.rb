# frozen_string_literal: true

class User::BaseController < ApplicationController
  before_action :authenticate_user!

  def dashboard_data
    @notifications = []
  end
end
