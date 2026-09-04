import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="simulator"
export default class extends Controller {
  static targets = [ "input", "result", "sliderDisplay" ]
  static values = {
    multiplier: { type: Number, default: 1.05 },
    baseAmount: { type: Number, default: 0 }
  }

  connect() {
    this.calculate()
  }

  calculate() {
    if (!this.hasInputTarget || !this.hasResultTarget) return
    
    const sliderVal = parseFloat(this.inputTarget.value) || 0
    const base = Number(this.baseAmountValue) || 0
    const mult = Number(this.multiplierValue) || 1.05
    
    if (this.hasSliderDisplayTarget) {
      this.sliderDisplayTarget.textContent = new Intl.NumberFormat('id-ID', { 
        style: 'currency', 
        currency: 'IDR', 
        minimumFractionDigits: 0,
        maximumFractionDigits: 0
      }).format(sliderVal)
    }

    const projected = (base + sliderVal) * mult
    
    const formatted = new Intl.NumberFormat('id-ID', { 
      style: 'currency', 
      currency: 'IDR', 
      minimumFractionDigits: 0,
      maximumFractionDigits: 0
    }).format(Math.round(projected))
    
    this.resultTarget.textContent = formatted
  }
}
