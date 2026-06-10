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

        namespace :finance do
          root to: 'dashboards#index'
          resources :dashboards, only: [:index]
          resources :accounts
          resources :records
          resources :plannings
          resources :savings do
            resources :saving_contributions
          end
          resources :insurances
          resources :investments do
            resources :investment_transactions
          end
          resources :loans do
            resources :loan_payments
          end
          resources :taxes
          resources :reports
          resources :record_templates
        end

        authenticated :user do
          root to: 'dashboard#dashboard', as: :authenticated_user_root
        end
      end
    end
  end
end
