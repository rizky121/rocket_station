// app/javascript/controllers/currency_input_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "raw"]
  static values = {
    allowDecimal: { type: Boolean, default: true }
  }

  connect() {
    this.inputElement = this.hasInputTarget ? this.inputTarget : this.element
    this.form = this.inputElement.closest("form")

    this.formatOnLoad()
    this.bindEvents()
  }

  disconnect() {
    if (this.submitHandler && this.form) {
      this.form.removeEventListener("submit", this.submitHandler)
    }
  }

  bindEvents() {
    this.inputElement.addEventListener("input", (e) => this.handleInput(e))
    this.inputElement.addEventListener("blur", () => this.handleBlur())

    if (this.form) {
      this.submitHandler = () => this.prepareForSubmit()
      this.form.addEventListener("submit", this.submitHandler)
    }
  }

  formatOnLoad() {
    const rawVal = this.inputElement.value
    if (rawVal) {
      this.inputElement.value = this.formatNumber(rawVal)
      this.syncRawValue(rawVal)
    }
  }

  handleInput(e) {
    const cursorPosition = this.inputElement.selectionStart
    const originalLength = this.inputElement.value.length

    const raw = this.cleanNumber(this.inputElement.value)
    const formatted = this.formatNumber(raw)
    this.inputElement.value = formatted

    this.syncRawValue(raw)

    // Adjust cursor position after formatting
    const newLength = formatted.length
    const diff = newLength - originalLength
    const newCursor = Math.max(0, cursorPosition + diff)
    this.inputElement.setSelectionRange(newCursor, newCursor)
  }

  handleBlur() {
    const raw = this.cleanNumber(this.inputElement.value)
    if (raw) {
      this.inputElement.value = this.formatNumber(raw)
    }
  }

  prepareForSubmit() {
    const raw = this.cleanNumber(this.inputElement.value)
    if (this.hasRawTarget) {
      this.rawTarget.value = raw
    } else {
      this.inputElement.value = raw
    }
  }

  syncRawValue(raw) {
    if (this.hasRawTarget) {
      this.rawTarget.value = raw
    }
  }

  cleanNumber(val) {
    if (!val) return ""
    let str = val.toString().trim()
    // Remove all dots (thousands separator) and non-numeric chars except comma/decimal
    str = str.replace(/\./g, "").replace(/[^0-9,]/g, "").replace(/,/g, ".")
    return str
  }

  formatNumber(val) {
    if (!val && val !== 0) return ""
    let str = val.toString().replace(/\./g, "").replace(/[^0-9]/g, "")
    if (!str) return ""

    // Format with dots as thousands separator (e.g. 1.000.000)
    return str.replace(/\B(?=(\d{3})+(?!\d))/g, ".")
  }
}
