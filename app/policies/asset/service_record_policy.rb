# frozen_string_literal: true

module Asset
  class ServiceRecordPolicy < ApplicationPolicy
    def index?
      true
    end

    def show?
      record.item.user_id == user.id
    end

    def create?
      record.item.user_id == user.id
    end

    def update?
      record.item.user_id == user.id
    end

    def destroy?
      record.item.user_id == user.id
    end

    class Scope < Scope
      def resolve
        scope.joins(:item).where(asset_items: { user_id: user.id })
      end
    end
  end
end
