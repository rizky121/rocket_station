// app/javascript/controllers/select2_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    placeholder: String,
    allowClear: Boolean,
    hideSearch: Boolean,
    dropdownParent: String
  }

  connect() {
    this.attempts = 0
    this.initSelect2()
  }

  disconnect() {
    const $ = window.$ || window.jQuery
    if ($ && $(this.element).data('select2')) {
      try {
        $(this.element).select2('destroy')
      } catch(e) {}
    }
  }

  initSelect2() {
    const $ = window.$ || window.jQuery
    if (!$ || !$.fn || !$.fn.select2) {
      if (this.attempts < 30) {
        this.attempts++
        setTimeout(() => this.initSelect2(), 100)
      }
      return
    }

    if ($(this.element).hasClass("select2-hidden-accessible")) {
      return
    }

    const placeholderText = this.hasPlaceholderValue 
      ? this.placeholderValue 
      : (this.element.getAttribute('placeholder') || 'Select an option')

    const options = {
      theme: 'bootstrap5',
      placeholder: placeholderText,
      allowClear: this.hasAllowClearValue ? this.allowClearValue : false,
      minimumResultsForSearch: this.hideSearchValue ? Infinity : 0,
      width: '100%',
      closeOnSelect: true
    }

    if (this.hasDropdownParentValue && $(this.dropdownParentValue).length) {
      options.dropdownParent = $(this.dropdownParentValue)
    }

    $(this.element).select2(options)

    // Sync change events back to DOM and Stimulus
    $(this.element).on('select2:select select2:unselect select2:clear change', () => {
      this.element.dispatchEvent(new Event('change', { bubbles: true }))
    })

    // Ensure dropdown closes upon selection
    $(this.element).on('select2:select', () => {
      try {
        $(this.element).select2('close')
      } catch(e) {}
    })
  }
}
