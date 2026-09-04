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
          resources :dashboards, only: [:index] do
            collection do
              post :toggle_masking
            end
          end
          resources :accounts do
            member do
              post :set_default
            end
          end
          resources :records do
            collection do
              get :quick_new
              post :bulk_destroy
              post :bulk_export
            end
          end
          resources :plannings do
            collection do
              post :starter_kit
            end
          end
          resources :savings do
            member do
              patch :pause
              patch :resume
              patch :complete
            end
            resources :saving_contributions
          end
          resources :insurances
          resources :investments do
            resources :investment_transactions
          end
          resources :loans do
            resources :loan_payments
          end
          resources :taxes do
            member do
              patch :file
              patch :pay
              patch :refund
            end
          end
          resources :reports
          resources :record_templates do
            member do
              post :generate_now
            end
            collection do
              post :starter_kit
            end
          end
        end

        authenticated :user do
          root to: 'dashboard#dashboard', as: :authenticated_user_root
        end
      end
    end
  end
end
