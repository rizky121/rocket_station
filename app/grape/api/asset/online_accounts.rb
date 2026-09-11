# frozen_string_literal: true

module API
  module Asset
    class OnlineAccounts < Grape::API
      resource :online_accounts do
        desc 'Return list of online accounts'
        get do
          accounts = ::Asset::OnlineAccount.where(user: current_user)
          present accounts, with: API::Representers::Asset::ItemRepresenter
        end
      end
    end
  end
end
