# frozen_string_literal: true

class Location < ApplicationRecord
  include Modules::PaperTrailable
  include Modules::OrderableResource

  acts_as_paranoid

  validates :name, :code, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[id name code]
  end
end

# == Schema Information
#
# Table name: locations
#
#  id         :integer          not null, primary key
#  name       :string
#  code       :string
#  type       :string
#  parent_id  :integer
#  deleted_at :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_locations_on_deleted_at  (deleted_at)
#  index_locations_on_parent_id   (parent_id)
#
