import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "nameInput", "providerInput", "coverageInput", "premiumInput",
    "cardPreview", "namePreview", "providerPreview", "coveragePreview",
    "premiumPreview", "iconBox"
  ]

  connect() {
    this.updateLivePreview()
  }

  parseAmount(val) {
    if (!val) return 0
    const clean = val.toString().replace(/[^\d]/g, '')
    return parseInt(clean, 10) || 0
  }

  formatRupiah(num) {
    return 'Rp ' + (num || 0).toLocaleString('id-ID')
  }

  updateLivePreview() {
    const curName = this.hasNameInputTarget ? this.nameInputTarget.value.trim() : ''
    const curProvider = this.hasProviderInputTarget ? this.providerInputTarget.value.trim() : ''
    const covNum = this.hasCoverageInputTarget ? this.parseAmount(this.coverageInputTarget.value) : 0
    const premNum = this.hasPremiumInputTarget ? this.parseAmount(this.premiumInputTarget.value) : 0

    if (this.hasNamePreviewTarget) this.namePreviewTarget.textContent = curName || 'Policy Name'
    if (this.hasProviderPreviewTarget) this.providerPreviewTarget.textContent = curProvider ? (`Provider: ${curProvider}`) : 'Provider: Not Specified'
    if (this.hasCoveragePreviewTarget) this.coveragePreviewTarget.textContent = this.formatRupiah(covNum)
    if (this.hasPremiumPreviewTarget) this.premiumPreviewTarget.textContent = this.formatRupiah(premNum)
  }

  applyCoverage(event) {
    const amt = event.currentTarget.getAttribute('data-amount')
    if (this.hasCoverageInputTarget && amt) {
      this.coverageInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.coverageInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      this.updateLivePreview()
    }
  }
}
