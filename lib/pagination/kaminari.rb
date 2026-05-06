# frozen_string_literal: true

module Pagination
  class Kaminari
    def self.paginate(collection, page, per_page)
      collection.page(page).per(per_page)
    end
  end
end
