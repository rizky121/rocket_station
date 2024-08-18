# frozen_string_literal: true

class User::BaseCrudController < User::BaseController
  include Modules::Crudable
end
