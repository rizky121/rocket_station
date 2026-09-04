// app/javascript/controllers/flatpickr_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    enableTime: Boolean,
    noCalendar: Boolean,
    dateFormat: String,
    altInput: Boolean,
    altFormat: String,
    minDate: String,
    maxDate: String,
    mode: String
  }

  connect() {
    this.attempts = 0
    this.initFlatpickr()
  }

  disconnect() {
    if (this.picker && typeof this.picker.destroy === "function") {
      this.picker.destroy()
    }
  }

  initFlatpickr() {
    const fp = window.flatpickr
    if (!fp) {
      if (this.attempts < 30) {
        this.attempts++
        setTimeout(() => this.initFlatpickr(), 100)
      }
      return
    }

    if (this.element._flatpickr) {
      return
    }

    const isEnableTime = this.hasEnableTimeValue ? this.enableTimeValue : false
    const defaultDateFormat = isEnableTime ? 'Y-m-d H:i' : 'Y-m-d'
    const defaultAltFormat = isEnableTime ? 'd M Y, H:i' : 'd M Y'

    const options = {
      enableTime: isEnableTime,
      noCalendar: this.hasNoCalendarValue ? this.noCalendarValue : false,
      dateFormat: this.hasDateFormatValue ? this.dateFormatValue : defaultDateFormat,
      altInput: this.hasAltInputValue ? this.altInputValue : true,
      altFormat: this.hasAltFormatValue ? this.altFormatValue : defaultAltFormat,
      mode: this.hasModeValue ? this.modeValue : 'single',
      onChange: (selectedDates, dateStr, instance) => {
        this.element.dispatchEvent(new Event('change', { bubbles: true }))
      }
    }

    if (this.hasMinDateValue) options.minDate = this.minDateValue
    if (this.hasMaxDateValue) options.maxDate = this.maxDateValue

    this.picker = fp(this.element, options)
  }
}
