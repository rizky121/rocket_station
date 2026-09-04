import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="collapsible"
export default class extends Controller {
  static targets = ["content", "icon", "label"]
  static values = {
    open: { type: Boolean, default: false }
  }

  connect() {
    if (this.hasOpenValue) {
      this.renderState(this.openValue)
    }
  }

  toggle(event) {
    if (event) event.preventDefault()
    if (!this.hasContentTarget) return

    const isCurrentlyOpen = !this.contentTarget.classList.contains("d-none") && this.contentTarget.style.display !== "none"
    this.renderState(!isCurrentlyOpen)
  }

  renderState(isOpen) {
    if (!this.hasContentTarget) return

    if (isOpen) {
      this.contentTarget.classList.remove("d-none")
      this.contentTarget.style.display = "block"
      if (this.hasIconTarget) {
        this.iconTarget.style.transform = "rotate(180deg)"
      }
      if (this.hasLabelTarget) {
        this.labelTarget.textContent = "Click to collapse"
      }
    } else {
      this.contentTarget.classList.add("d-none")
      this.contentTarget.style.display = "none"
      if (this.hasIconTarget) {
        this.iconTarget.style.transform = "rotate(0deg)"
      }
      if (this.hasLabelTarget) {
        this.labelTarget.textContent = "Click to expand"
      }
    }
  }
}
