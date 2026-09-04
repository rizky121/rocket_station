import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="dashboard-customizer"
export default class extends Controller {
  static targets = [ "card", "toggleCheckbox" ]

  connect() {
    this.applyPreferences()
  }

  toggle(event) {
    const cardId = event.currentTarget.dataset.cardId
    const isChecked = event.currentTarget.checked
    const card = this.cardTargets.find(c => c.id === cardId)
    
    if (card) {
      card.style.display = isChecked ? "" : "none"
      
      // Save preference
      let prefs = JSON.parse(localStorage.getItem("fintrack-dashboard-prefs") || "{}")
      prefs[cardId] = isChecked
      localStorage.setItem("fintrack-dashboard-prefs", JSON.stringify(prefs))
    }
  }

  applyPreferences() {
    const prefs = JSON.parse(localStorage.getItem("fintrack-dashboard-prefs") || "{}")
    
    this.cardTargets.forEach(card => {
      if (prefs[card.id] === false) {
        card.style.display = "none"
      }
    })

    if (this.hasToggleCheckboxTargets) {
      this.toggleCheckboxTargets.forEach(checkbox => {
        const cardId = checkbox.dataset.cardId
        if (prefs[cardId] === false) {
          checkbox.checked = false
        }
      })
    }
  }
}
