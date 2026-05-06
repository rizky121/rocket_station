# frozen_string_literal: true

module Modules
  module SoftDeletable
    extend ActiveSupport::Concern

    included do
      self.resource_action  += %w[deleted_detail permanent_destroy restore]
      self.resources_action += %w[deleted]

      helper_method :soft_delete_page?
    end

    def deleted
      yield if block_given?

      respond_to do |format|
        format.html
        format.json { render json: resources, status: 200 }
        format.js
      end
    end

    def deleted_detail
      yield if block_given?

      respond_to do |format|
        format.html
        format.json { render json: resource, status: 200 }
        format.js
      end
    end

    def restore
      yield if block_given?

      resource.restore
      respond_to do |format|
        notice_message = t('flashes.notices.restored', model_name: resource_name('string'))
        flash[:notice] ||= notice_message
        format.html { redirect_to next_redirect_path and return }
        format.json { head status: 204 }
        format.js
      end
    end

    def permanent_destroy
      yield if block_given?

      resource.really_destroy!
      respond_to do |format|
        notice_message = t('flashes.notices.permanent_destroyed', model_name: resource_name('string'))
        flash[:notice] ||= notice_message
        format.html { redirect_to next_redirect_path and return }
        format.json { render json: { redirect_path: next_redirect_path }, status: 200 }
        format.js
      end
    end

    def soft_delete_page?
      %w[deleted deleted_detail permanent_destroy restore].include?(action_name)
    end

    private

    def eager_loaded_model
      return super.only_deleted if soft_delete_page?

      super
    end

    # Override destroy_record Module Crudable
    def destroy_record
      resource.deleted_at = Time.current
      resource.save
    end
  end
end
