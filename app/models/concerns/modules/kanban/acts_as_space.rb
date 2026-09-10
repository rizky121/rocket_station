# frozen_string_literal: true

# Base Kanban module
module Modules
  module Kanban
    module ActsAsSpace
      def self.included(base)
        base.extend ClassMethods
      end

      module ClassMethods
        def acts_as_space(**opts, &block)
          default = {
            as: 'workspace',
            connected_to: nil,
            connections_klass: nil,
            connections_name: '',
            owned_by: 'User'
          }.freeze

          opts = opts.symbolize_keys
          merged_opts = default.merge(opts)

          class_attribute :_acts_as_space_opts, default: merged_opts, instance_accessor: false
          self._acts_as_space_opts = merged_opts

          if block_given? && respond_to?(:acts_as_space_config_class)
            config = acts_as_space_config_class.new(self)
            config.instance_exec(&block)
          end

          options                  = send('_acts_as_space_opts')
          as_klass                 = options[:as].to_s.presence
          connected_to_klass       = options[:connected_to].to_s.presence
          connections_klass        = options[:connections_klass].to_s.presence
          connections_assoc_name   = options[:connections_name].to_s.presence
          connections_assoc_name ||= connections_klass.demodulize.downcase.pluralize
          connections_constant     = connections_klass.safe_constantize

          raise "#{connections_constant} is not a constant" if connections_constant.blank?

          belongs_to :ownerable,   polymorphic: true
          belongs_to :connectable, polymorphic: true

          class_eval <<-CODE, __FILE__, __LINE__ + 1
            has_many '#{connections_assoc_name}'.to_sym, class_name: '#{connections_klass}', as: :connectable
            accepts_nested_attributes_for '#{connections_assoc_name}', reject_if: :all_blank, allow_destroy: true
            alias_method '#{connections_assoc_name}'.to_sym, '#{connections_assoc_name}'.to_sym
            alias_method '#{connections_assoc_name}='.to_sym, '#{connections_assoc_name}='.to_sym
          CODE

          connections_constant.class_eval <<-CODE, __FILE__, __LINE__ + 1
            belongs_to :connectable, polymorphic: true
            alias_method '#{as_klass}'.to_sym, :connectable
            alias_method '#{as_klass}='.to_sym, 'connectable='.to_sym
          CODE

          return unless connected_to_klass.present?

          connected_to_constant = connected_to_klass.safe_constantize
          parent_options        = connected_to_constant.send('_acts_as_space_opts')
          parent_as_klass       = parent_options[:as].to_s
          return unless parent_as_klass.present?

          connections_constant.class_eval <<-CODE, __FILE__, __LINE__ + 1
            delegate '#{parent_as_klass}'.to_sym, to: '#{as_klass}'.to_sym
          CODE
        end
      end
    end
  end
end
