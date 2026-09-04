import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="anchor-preview"
export default class extends Controller {
  static targets = [ "input", "previewMessage", "previewBar" ]
  static values = {
    budgetLimit: Number,
    currentSpent: Number
  }

  connect() {
    this.updatePreview()
  }

  updatePreview() {
    if (!this.hasInputTarget || !this.hasPreviewMessageTarget) return

    // Get input value (remove dots for currency)
    const rawVal = this.inputTarget.value.replace(/\./g, '')
    const inputVal = parseInt(rawVal, 10) || 0
    
    if (inputVal === 0) {
      this.previewMessageTarget.innerHTML = ""
      if (this.hasPreviewBarTarget) this.previewBarTarget.style.width = "0%"
      return
    }

    const totalProjected = this.currentSpentValue + inputVal
    const limit = this.budgetLimitValue
    
    if (limit <= 0) return

    const percentage = Math.min(Math.round((totalProjected / limit) * 100), 100)
    
    let colorClass = "var(--ft-growth)"
    if (percentage >= 100) {
      colorClass = "var(--ft-risk)"
    } else if (percentage >= 80) {
      colorClass = "var(--ft-warning)"
    }

    const projectedFormatted = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', minimumFractionDigits: 0 }).format(totalProjected)
    const limitFormatted = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', minimumFractionDigits: 0 }).format(limit)

    this.previewMessageTarget.innerHTML = `This will bring utilization to <span style="color: ${colorClass}; font-weight: bold;">${projectedFormatted}</span> / ${limitFormatted} (${percentage}%)`
    
    if (this.hasPreviewBarTarget) {
      this.previewBarTarget.style.width = `${percentage}%`
      this.previewBarTarget.style.backgroundColor = colorClass
    }
  }
}
