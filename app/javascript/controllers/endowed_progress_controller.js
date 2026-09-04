import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="endowed-progress"
export default class extends Controller {
  static targets = [ "bar", "text" ]
  static values = {
    progress: Number
  }

  connect() {
    // Check if dismissed in local storage
    if (localStorage.getItem("fintrack-wealth-engine-dismissed") === "true") {
      this.element.style.display = "none"
      return
    }
    
    // Animate progress on load to give endowed progress effect
    setTimeout(() => {
      if (this.hasBarTarget) {
        this.barTarget.style.width = `${this.progressValue}%`
      }
    }, 300)
  }

  dismiss() {
    localStorage.setItem("fintrack-wealth-engine-dismissed", "true")
    this.element.style.opacity = "0"
    setTimeout(() => {
      this.element.style.display = "none"
    }, 300)
  }
}
