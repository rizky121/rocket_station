# frozen_string_literal: true

module Asset
  class ItemPolicy < ApplicationPolicy
    def index?
      true
    end

    def show?
      record.user_id == user.id
    end

    def create?
      true
    end

    def update?
      record.user_id == user.id
    end

    def destroy?
      record.user_id == user.id
    end

    class Scope < Scope
      def resolve
        scope.where(user_id: user.id)
      end
    end
  end
end
