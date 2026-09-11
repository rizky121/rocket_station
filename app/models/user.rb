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

  # Finance
  has_many :finance_accounts,                 class_name: 'Finance::Account',                 dependent: :destroy
  has_many :finance_records,                  class_name: 'Finance::Record',                  dependent: :destroy
  has_many :finance_record_templates,         class_name: 'Finance::RecordTemplate',          dependent: :destroy
  has_many :finance_plannings,                class_name: 'Finance::Planning',                dependent: :destroy
  has_many :finance_savings,                  class_name: 'Finance::Saving',                  dependent: :destroy
  has_many :finance_saving_contributions,     through: :finance_savings,
                                              source: :saving_contributions
  has_many :finance_insurances,               class_name: 'Finance::Insurance',               dependent: :destroy
  has_many :finance_investments,              class_name: 'Finance::Investment',              dependent: :destroy
  has_many :finance_investment_transactions,  through: :finance_investments,
                                              source: :investment_transactions
  has_many :finance_loans,                    class_name: 'Finance::Loan',                    dependent: :destroy
  has_many :finance_loan_payments,            through: :finance_loans,                        source: :loan_payments
  has_many :finance_counterparty_loans,       class_name: 'Finance::Loan',
                                              foreign_key: :counterparty_user_id
  has_many :finance_taxes,                    class_name: 'Finance::Tax',                     dependent: :destroy
  has_many :finance_reports,                  class_name: 'Finance::Report',                  dependent: :destroy

  # Assets
  has_many :asset_items,          class_name: 'Asset::Item',          dependent: :destroy
  has_many :asset_subscriptions,  class_name: 'Asset::Subscription',  dependent: :destroy
  has_many :asset_licenses,       class_name: 'Asset::DigitalLicense', dependent: :destroy
  has_many :asset_vehicles,       class_name: 'Asset::Vehicle',        dependent: :destroy
  has_many :asset_real_estates,   class_name: 'Asset::RealEstate',     dependent: :destroy
  has_many :asset_reminders,      class_name: 'Asset::Reminder',       through: :asset_items, source: :reminders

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
#  id                     :integer          not null, primary key
#  about                  :text
#  access_token           :string           not null
#  address                :string           not null
#  api_auth               :json
#  avatar_data            :text
#  banner_data            :text
#  city_id                :integer          not null
#  confirmation_sent_at   :datetime
#  confirmation_token     :string
#  confirmed_at           :datetime
#  contact_no             :string
#  country_id             :integer          not null
#  created_at             :datetime         not null
#  date_of_birth          :datetime
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string           not null
#  gender                 :string
#  last_name              :string           not null
#  postcode               :integer          not null
#  preferences            :json
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  state_id               :integer          not null
#  status                 :string
#  unconfirmed_email      :string
#  updated_at             :datetime         not null
#  user_type              :integer          not null
#  username               :string           not null
#  visibility             :integer
#
