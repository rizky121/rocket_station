# frozen_string_literal: true

module Modules
  module PublicActivitiable
    extend ActiveSupport::Concern

    included do
      include PublicActivity::Model
    end

    class_methods do
      def activities(obj = nil, owner: nil, key: nil, param_likes: [], combine: 'AND', param_like_case_sensitive: false)
        obj ||= self
        q     = new.activity_query_generator(obj, owner: owner, key: key)
        like  = param_like_case_sensitive ? 'ILIKE' : 'LIKE'

        if param_likes.present?
          if param_likes.is_a?(Array) && param_likes.size > 1
            param_likes.each { |param_like| q.push("parameters #{like} '%#{param_like}%'") }
          end
          q.push("parameters #{like} '%#{param_likes}%'") if param_likes.is_a?(String)
        end

        query = q.join(" #{combine} ")

        PublicActivity::Activity.where(query)
      end
    end

    def create_activity_log(key, owner, params = {})
      key = 'update' if key.blank?
      create_activity(key, owner: owner, parameters: params) if key.present? && valid?
    end

    def activities(owner: nil, key: nil, param_likes: [], combine: 'AND', param_like_case_sensitive: false)
      options = {
        owner: owner, key: key, param_likes: param_likes, combine: combine,
        param_like_case_sensitive: param_like_case_sensitive
      }
      self.class.activities(self, **options)
    end

    def activity_query_generator(obj = self, owner: nil, key: nil)
      query = []
      query << "trackable_type = '#{obj.name}'" if obj.is_a?(Class)
      query << "trackable_type = '#{obj.class.name}' AND trackable_id = #{obj.id}" if obj.respond_to?(:id)
      query << "owner_id = #{owner.id} AND owner_type = '#{owner.class.name}'" if owner.present?
      query << "key = '#{key}'" if key.present?

      query
    end
  end
end
