# frozen_string_literal: true

class User < ApplicationRecord
  include AvatarUploader::Attachment(:avatar)
  include BannerUploader::Attachment(:banner)
  include Modules::ApiAccess
  include Modules::Cryptor
  include Modules::KeyPerformanceIndicator
  include Modules::PaperTrailable
  # include Modules::PublicActivitiable

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :confirmable, :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # tracked owner: proc { |controller, _model| controller&.current_user }
  # tracked recipient: proc { |controller, _model| controller&.current_user }

  belongs_to :city
  belongs_to :country
  belongs_to :state

  # has_many :assignments,      dependent: :nullify
  # has_many :attachments,      dependent: :nullify, as: :uploader
  # has_many :documentations,   dependent: :nullify
  # has_many :owned_workspaces, dependent: :nullify, foreign_key: 'owner_id', class_name: 'Workspace'
  # has_many :reports,          dependent: :nullify
  # has_many :standups,         dependent: :nullify
  # has_many :performances,     dependent: :destroy
  # has_many :team_members,     dependent: :destroy
  # has_many :linked_apps,      dependent: :destroy, as: :linkable

  # has_many :teams, through: :team_members
  # has_many :tasks, through: :assignments
  # has_many :checklists, through: :tasks

  # has_and_belongs_to_many :billings

  enum :user_type, { user: 0, owner: 1 }
  enum :visibility, { online: 0, idle: 1, do_not_disturb: 2, invisible: 3, offline: 4 }

  scope :online_state,  -> { where(visibility: %w[online idle do_not_disturb]) }
  scope :offline_state, -> { where(visibility: %w[invisible offline]) }

  validates_presence_of :first_name, :last_name, :user_type
  validates_presence_of :address, :postcode, :city_id, :country_id, :state_id

  def full_name
    "#{first_name} #{last_name}"
  end

  def initial_name
    "#{first_name.to_s[0]}#{last_name.to_s[0]}".upcase
  end

  # def workspaces
  #   Workspace.where(id: teams.where(teamable_type: 'Workspace').pluck(:teamable_id))
  # end

  # def folders
  #   Folder.where(id: teams.where(teamable_type: 'Folder').pluck(:teamable_id))
  # end

  # def lists
  #   List.where(folder_id: folders.ids)
  # end

  # def folder_task_count(folder)
  #   tasks.where(folder: folder.id).count
  # end

  def set_visibility(state_visibility = 'online')
    return nil unless self.class.visibilities.include?(state_visibility)

    send("#{state_visibility}!")
  end

  def self.ransackable_attributes(_auth_object = nil)
    %w[
      id first_name last_name username email gender address postcode contact_no
      date_of_birth status about preferences country_id state_id city_id visibility
    ]
  end
end

# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  about                  :text
#  access_token           :string           not null
#  address                :string           not null
#  api_auth               :jsonb
#  avatar_data            :text
#  banner_data            :text
#  confirmation_sent_at   :datetime
#  confirmation_token     :string
#  confirmed_at           :datetime
#  contact_no             :string
#  date_of_birth          :datetime
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string           not null
#  gender                 :string
#  last_name              :string           not null
#  postcode               :integer          not null
#  preferences            :jsonb
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  status                 :string
#  unconfirmed_email      :string
#  user_type              :integer          not null
#  username               :string           not null
#  visibility             :integer
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  city_id                :bigint           not null
#  country_id             :bigint           not null
#  state_id               :bigint           not null
#
# Indexes
#
#  index_users_on_access_token          (access_token) UNIQUE
#  index_users_on_city_id               (city_id)
#  index_users_on_country_id            (country_id)
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_state_id              (state_id)
#  index_users_on_user_type             (user_type)
#  index_users_on_visibility            (visibility)
#
