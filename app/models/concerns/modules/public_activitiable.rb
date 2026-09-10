# frozen_string_literal: true

module Modules
  module PublicActivitiable
    extend ActiveSupport::Concern

    included do
      include PublicActivity::Model
    end

    def create_activity_log(key, owner, params = {})
      key = 'update' if key.blank?
      create_activity(key, owner: owner, parameters: params) if key.present? && valid?
    end
  end
end
