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
#  code       :string
#  created_at :datetime         not null
#  deleted_at :datetime
#  name       :string
#  parent_id  :integer
#  type       :string
#  updated_at :datetime         not null
#
