# frozen_string_literal: true

module Modules
  module Crudable
    extend ActiveSupport::Concern

    included do
      class_attribute :additional_parameters
      class_attribute :init_relations
      class_attribute :index_all_records
      class_attribute :model_resource
      class_attribute :ordering_field
      class_attribute :ordering_direction
      class_attribute :redirect_path
      class_attribute :render_action
      class_attribute :resource_action
      class_attribute :resource_loads
      class_attribute :resources_action
      class_attribute :resources_query
      class_attribute :scoped_routes
      class_attribute :flash_messages

      self.additional_parameters = []
      self.init_relations        = { has_one: [], has_many: [] }
      self.index_all_records     = false
      self.ordering_field        = :created_at
      self.ordering_direction    = :desc
      self.resource_action       = %w[new show create edit update destroy]
      self.resource_loads        = {}
      self.resources_action      = %w[index export]
      self.resources_query       = {}
      self.redirect_path         = nil
      self.render_action       ||= :new
      self.scoped_routes         = false
      self.flash_messages        = {
        create: 'I18n.t("flashes.notices.created", model_name: resource_name("localization"))',
        update: 'I18n.t("flashes.notices.updated", model_name: resource_name("localization"))',
        destroy: 'I18n.t("flashes.notices.destroyed", model_name: resource_name("localization"))'
      }

      before_action :get_resource
    end

    def index
      yield if block_given?

      respond_to do |format|
        format.html
        format.json { render json: resources, status: 200 }
        format.js
      end
    end

    def new
      yield if block_given?
      initialize_relations

      respond_to do |format|
        format.html
        format.json { render json: resource, status: 200 }
        format.js
      end
    end

    def create
      yield if block_given?

      respond_to do |format|
        if resource.save
          flash[:notice] = eval(flash_messages[:create])
          format.html { redirect_to next_redirect_path and return }
          format.json { render json: resource, status: 201 }
        else
          message         = resource&.errors&.full_messages
          flash[:alert] ||= message.present? ? message : t('flashes.alerts.create')
          data_collection if defined?(data_collection)
          default_form_value if defined?(default_form_value)
          format.html { render render_action }
          format.json { render error: errors, status: 422 }
        end
        format.js
      end
    end

    def show
      yield if block_given?

      respond_to do |format|
        format.html
        format.json { render json: resource, status: 200 }
        format.js
      end
    end

    def edit
      yield if block_given?
      initialize_relations

      respond_to do |format|
        format.html
        format.json { render json: resource, status: 200 }
        format.js
      end
    end

    def update
      yield if block_given?

      respond_to do |format|
        if resource.update(given_params)
          flash[:notice] = eval(flash_messages[:update])
          format.html { redirect_to next_redirect_path and return }
          format.json { render json: resource, status: 200 }
        else
          message         = resource&.errors&.full_messages
          flash[:alert] ||= message.present? ? message : t('flashes.alerts.update')
          data_collection if defined?(data_collection)
          default_form_value if defined?(default_form_value)
          format.html { render :edit }
          format.json { render error: errors, status: 422 }
        end
        format.js
      end
    end

    def destroy
      yield if block_given?

      respond_to do |format|
        if destroy_record
          flash[:notice] = eval(flash_messages[:destroy])
          json_response = { content: { redirect_path: next_redirect_path }, status: 200 }
        else
          flash[:alert] ||= t('flashes.alerts.destroy', model_name: resource_name('localization'))
          json_response = { content: { error: resource.errors.full_messages.join(', ') }, status: 403 }
        end

        format.html { redirect_to next_redirect_path and return }
        format.json { render json: json_response[:content], status: json_response[:status] }
        format.js
      end
    end

    private

    def resource
      get_variable(resource_name)
    end

    def resources
      get_variable(resources_name)
    end

    def get_resource
      if mine.resources_action.include?(action_name)
        set_variable(resources_name, load_resources)
      elsif mine.resource_action.include?(action_name)
        set_variable(resource_name, set_resource)
      end
    end

    def load_resources(index_all = index_all_records)
      return eager_loaded_model.order(ordering_field => ordering_direction) if index_all || !model.respond_to?(:ransack)

      @q = eager_loaded_model.ransack(ransack_params)
      @q.result.order(ordering_field => ordering_direction).page(params[:page])
    end

    def object_id
      params[:id] || params["#{resource_name}_id"]
    end

    def get_variable(name)
      instance_variable_get("@#{name}")
    end

    def next_redirect_path
      target_path = mine.redirect_path || redirect_path

      begin
        return eval(target_path) if target_path.instance_of?(String)
        return target_path unless target_path.blank?
        return scoped_polymorphic_url if scoped_routes

        unscoped_polymorphic_url
      rescue StandardError
        raise ActionController::RoutingError.new(params[:path]), t('flashes.alerts.not_found_redirect_path')
      end
    end

    def scoped_polymorphic_url
      plural_key = resource_name.to_s.pluralize.to_sym
      if %w[destroy permanent_destroy export].include?(action_name)
        return polymorphic_url([current_controller_path, plural_key])
      end

      return "#{polymorphic_url([current_controller_path, plural_key])}/#{resource.id}" if resource.present?

      polymorphic_url([current_controller_path, plural_key])
    end

    def unscoped_polymorphic_url
      if %w[destroy permanent_destroy export].include?(action_name)
        return polymorphic_url([current_controller_path, model])
      end

      polymorphic_url([current_controller_path, resource])
    end

    def set_variable(name, value = nil)
      instance_variable_set("@#{name}", value)
    end

    def set_resource
      return model.new(given_params) if %w[new create].include?(action_name)
      return eager_loaded_model.friendly.find(object_id) if model.respond_to?(:friendly)

      eager_loaded_model.find(object_id)
    end

    def initialize_relations
      init_relations[:has_one].each do |relation|
        if resource.respond_to?("build_#{relation}") && resource.send(relation).blank?
          resource.send("build_#{relation}")
        end
      end

      init_relations[:has_many].each do |relation|
        if resource.send(relation).is_a?(ActiveRecord::Associations::CollectionProxy)
          resource.send(relation).first_or_initialize
        end
      end
    end

    def destroy_record
      resource.valid? && resource.destroy
    end

    def given_params
      yield if block_given?
      return {} if params[resource_name].blank?

      params.require(resource_name).permit(model.column_names, mine.additional_parameters, multi_language_attributes)
    end

    def multi_language_attributes
      return unless model.respond_to?(:mobility_attributes)

      model.translated_fields + model.validated_multi_language_fields
    end

    def namespaced_resources
      %w[Asset Connection Ecommerce Elibrary Finance Project Tracker]
    end

    def model
      is_namespace = namespaced_resources.map do |namespaced_resource|
        mine.name.include?(namespaced_resource)
      end
      return resource_name.to_s.camelize.constantize unless is_namespace.include?(true)

      model_instance  = mine.name.split('::')
      model_namespace = model_instance[1].camelize
      model_new_name  = model_name.to_s.camelize
      "#{model_namespace}::#{model_new_name}".constantize
    end

    def model_name
      resource_name('string').downcase.gsub(' ', '_')
    end

    def eager_loaded_model
      if resources_query.present? && resources_action.include?(action_name)
        return model.eager_load(mine.resource_loads).where(resources_query)
      end

      model.eager_load(mine.resource_loads)
    end

    def resource_name(return_format = 'sym')
      mine.model_resource ||= default_resource_name
      return mine.model_resource.to_s if return_format.eql?('string')
      return t("global.#{mine.model_resource}") if return_format.eql?('localization')

      mine.model_resource
    end

    def resources_name
      resource_name.to_s.pluralize
    end

    def default_resource_name
      mine.name.gsub('Controller', '').split('::').last.underscore.singularize.to_sym
    end

    def mine
      self.class
    end
  end
end
