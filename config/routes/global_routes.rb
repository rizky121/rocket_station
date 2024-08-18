# frozen_string_literal: true

module GlobalRoutes
  def self.extended(router)
    router.instance_exec do
      resources(:workspaces) do
        resources(:team_managements) # => get :assignments

        member do
          get(:setting)
          get(:update_setting)
          get(:leave)
        end
      end
      resources(:folders) do
        resources(:documentations)
        resources(:labels, except: %i[index show new edit])
        resources(:lists, except: %i[show])
        resources(:tags, except: %i[index show new edit])
        resources(:team_members, except: %i[show]) # => get :assignments
        resources(:tasks, except: %i[index]) do
          member do
            get(:assignments)
            get(:attachments)
            get(:checklists)
            post(:duplicate)
            get(:comments)
            post(:upload_attachments)
            put(:move)
          end
        end

        member do
          put(:switch_mode)
          get(:setting)
          get(:members)
          get(:stats)
        end
      end
      resources(:activities, only: %i[index]) do
        collection do
          get(:folder)
          get(:task)
          get(:user)
        end
      end
      resources(:attachments, only: :destroy)
      resources(:linked_apps)
      resources(:notifications, except: %i[new edit])
      resources(:daily_standups, controller: :standups)
      resources(:daily_reports, controller: :reports)
      resources(:trays, only: %i[create destroy])

      get 'switch_workspace/:workspace_id', to: 'application#switch_workspace', as: :switch_workspace
    end
  end
end
