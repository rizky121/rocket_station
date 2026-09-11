# frozen_string_literal: true

module User
  module Asset
    class ItemsController < BaseController
      before_action :set_item, only: %i[show edit update destroy]

      def index
        @items = current_user.asset_items
      end

      def show; end

      def new
        @item = current_user.asset_items.new
      end

      def edit; end

      def create
        @item = current_user.asset_items.new(item_params)

        if @item.save
          redirect_to user_asset_items_path, notice: 'Asset item was successfully created.'
        else
          render :new, status: :unprocessable_entity
        end
      end

      def update
        if @item.update(item_params)
          redirect_to user_asset_item_path(@item), notice: 'Asset item was successfully updated.'
        else
          render :edit, status: :unprocessable_entity
        end
      end

      def destroy
        @item.destroy
        redirect_to user_asset_items_path, notice: 'Asset item was successfully destroyed.'
      end

      private

      def set_item
        @item = current_user.asset_items.find(params[:id])
      end

      def item_params
        params.require(:asset_item).permit(
          :type, :asset_class, :name, :description, :external_url, :notes, :provider, :status,
          :acquired_at, :purchase_price_cents, :current_value_cents, :cover_image, :documents,
          :billing_cycle, :billing_amount_cents, :next_billing_at, :expires_at, :license_key, :seat_count,
          :brand, :model_name, :manufacture_year, :serial_number, :condition, :physical_location,
          :warranty_expires_at, :last_service_at, :next_service_at
        )
      end
    end
  end
end
