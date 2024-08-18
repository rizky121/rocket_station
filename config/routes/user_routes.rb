# frozen_string_literal: true

module UserRoutes
  def self.extended(router)
    router.instance_exec do
      namespace :user do
        get :dashboard, to: 'dashboard#dashboard', as: :dashboard
        # put :customize_widgets, to: 'dashboard#customize_widgets', as: :customize_widgets

        # resource(:profiles, only: %i[show edit update]) do
        #   collection do
        #     get :card
        #     get :setting
        #     get :stats
        #     put :set_status
        #     put :update_setting
        #     put :set_visibility
        #     get :custom_visibility
        #     put :change_password
        #   end
        # end

        authenticated :user do
          root to: 'dashboard#dashboard', as: :authenticated_user_root
        end
      end
    end
  end
end
