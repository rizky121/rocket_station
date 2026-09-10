import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "grossInput", "deductionsInput", "taxAmountInput", "taxPaidInput",
    "grossPreview", "deductionsPreview", "taxablePreview", "taxDuePreview",
    "taxPaidPreview", "netTaxPreview", "netTaxLabel"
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
    const gross = this.hasGrossInputTarget ? this.parseAmount(this.grossInputTarget.value) : 0
    const deductions = this.hasDeductionsInputTarget ? this.parseAmount(this.deductionsInputTarget.value) : 0
    const taxable = Math.max(gross - deductions, 0)
    const taxDue = this.hasTaxAmountInputTarget ? this.parseAmount(this.taxAmountInputTarget.value) : 0
    const taxPaid = this.hasTaxPaidInputTarget ? this.parseAmount(this.taxPaidInputTarget.value) : 0
    const netDiff = taxDue - taxPaid

    if (this.hasGrossPreviewTarget) this.grossPreviewTarget.textContent = this.formatRupiah(gross)
    if (this.hasDeductionsPreviewTarget) this.deductionsPreviewTarget.textContent = '- ' + this.formatRupiah(deductions)
    if (this.hasTaxablePreviewTarget) this.taxablePreviewTarget.textContent = this.formatRupiah(taxable)
    if (this.hasTaxDuePreviewTarget) this.taxDuePreviewTarget.textContent = this.formatRupiah(taxDue)
    if (this.hasTaxPaidPreviewTarget) this.taxPaidPreviewTarget.textContent = this.formatRupiah(taxPaid)

    if (this.hasNetTaxPreviewTarget) {
      if (netDiff > 0) {
        this.netTaxPreviewTarget.textContent = this.formatRupiah(netDiff)
        this.netTaxPreviewTarget.style.color = 'var(--ft-risk)'
      } else if (netDiff === 0 && taxDue > 0) {
        this.netTaxPreviewTarget.textContent = 'Rp 0 (Fully Settled)'
        this.netTaxPreviewTarget.style.color = 'var(--ft-growth)'
      } else {
        this.netTaxPreviewTarget.textContent = 'Rp 0'
        this.netTaxPreviewTarget.style.color = 'var(--ft-text-primary)'
      }
    }

    if (this.hasNetTaxLabelTarget) {
      this.netTaxLabelTarget.textContent = (netDiff > 0) ? 'Remaining Tax Payable' : 'Tax Balance'
    }
  }

  applyPtkp(event) {
    const amt = event.currentTarget.getAttribute('data-amount')
    if (this.hasDeductionsInputTarget && amt) {
      this.deductionsInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.deductionsInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      this.updateLivePreview()
    }
  }
}
