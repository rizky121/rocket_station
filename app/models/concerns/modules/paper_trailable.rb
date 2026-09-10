# frozen_string_literal: true

module Modules
  module PaperTrailable
    extend ActiveSupport::Concern

    included do
      attr_accessor :not_track_version

      has_paper_trail

      before_save :disable_paper_trail?
    end

    def retrieve_version(version_id = nil)
      versions.find_by(id: version_id)
    end

    def retrieve_version_by(query = {})
      versions.where(query).last
    end

    def last_version
      versions.last
    end

    def get_previous_version(version_id = nil, with_relation = false)
      version = retrieve_version(version_id)
      version = last_version if version_id.blank?
      return version.try(:reify, { has_one: true, has_many: true, belongs_to: true }) if with_relation

      version.try(:reify)
    end

    def get_previous_version_by(query = {}, with_relation = false)
      version = retrieve_version_by(query)
      version = last_version if query.blank?
      return version.try(:reify, { has_one: true, has_many: true, belongs_to: true }) if with_relation

      version.try(:reify)
    end

    def revert_to_version(version_id = nil)
      object_version = get_previous_version(version_id)
      version        = retrieve_version(version_id)

      if object_version.present?
        object_version.not_track_version = true
        # destroy reverted version, to prevent re-create / duplicate paper trail version
        version.destroy if object_version.save
      end

      version
    end

    def revert_to_version_by(query = {})
      version        = retrieve_version_by(query)
      object_version = get_previous_version_by(query)

      if object_version.present?
        object_version.not_track_version = true
        object_version.save
      end

      version
    end

    def disable_paper_trail?
      PaperTrail.enabled = !not_track_version
    end
  end
end
