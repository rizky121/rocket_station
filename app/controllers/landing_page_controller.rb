# frozen_string_literal: true

class LandingPageController < ApplicationController
  def index
    redirect_to(new_user_session_path, notice: 'Please sign in to access Teratur.in')
  end
end
