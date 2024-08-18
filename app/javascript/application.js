import "@hotwired/turbo-rails"
import Rails from "@rails/ujs"
import "vendor/js/initialize"
import "vendor/js/plugin"
import "vendor/js/component"
import "vendor/js/custom"
import "vendor/js/layout"
import "controllers"

Rails.start()

window.Rails = Rails
