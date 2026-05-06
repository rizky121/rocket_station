# # frozen_string_literal: true

# ActiveSupport::Reloader.to_prepare do
#   # if Ewallet::Wallet.included_modules.exclude?(Ewallet::Models::WalletDecorator)
#   #   Ewallet::Wallet.prepend(Ewallet::Models::WalletDecorator)
#   # end
#   # if Ewallet::Account.included_modules.exclude?(Ewallet::Models::AccountDecorator)
#   #   Ewallet::Account.prepend(Ewallet::Models::AccountDecorator)
#   # end
# end

# Ewallet.setup do |config|
#   config.set_balance_caching do |account, balance, opts = {}|
#     cache_key = "#{account.id}-#{account.currency}"

#     Rails.cache.fetch(cache_key, { expires_in: 24.hours }.merge(opts)) do
#       if balance.is_a?(Proc)
#         balance = account.instance_exec(&balance)
#       else
#         balance
#       end
#     end
#   end

#   config.set_default_issuer do
#     # ::Finance::Record.first_or_create
#   end
#   config.set_default_currency 'IDR'
#   config.set_default_currencies %w[IDR USD]

#   # config.api do |api|
#   #   api.authenticate! do
#   #     User.first
#   #   end
#   #   api.current_ewallet_issuer! do
#   #     Tenant.first
#   #   end
#   #   api.current_ewallet_holder! do
#   #     User.first
#   #   end
#   #   api.draw_callbacks do
#   #     namespace :issuer do
#   #       # callback :before do
#   #       #   params
#   #       # end
#   #       endpoint :wallets do
#   #         # callback :set_presenter_class do
#   #         #   "WalletPresenter"
#   #         # end
#   #       end
#   #     end
#   #   end
#   #   api.pagination.configure do |pagination|
#   #     per_page_count= 50
#   #     total= "Total"
#   #     per_page= "Per-Page"
#   #     page= nil
#   #     total_page= "Total-Pages"
#   #     last_page= "Last-Page"
#   #     base_url= nil
#   #     include_total=true
#   #     paginator=:pagy
#   #   end
#   # end

#   config.events.configure do |event|
#     # event.subscribe 'wallet.after_create', AfterConversationCreate.new
#     event.subscribe 'wallet.after_create' do |wallet|
#       # Check on rails if there is blocker / breaking changes. Don't use if there is an error
#       # wallet.touch
#     end
#   end
# end
