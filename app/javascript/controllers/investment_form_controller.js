import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "nameInput", "platformInput", "valueInput", "costInput", "qtyInput", "typeSelect",
    "cardPreview", "namePreview", "typeBadge", "iconBox", "iconGlyph",
    "platformPreview", "unitsPreview", "valuationPreview", "costPreview", "pnlBadge",
    "assetClassBtn"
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
    const curPlatform = this.hasPlatformInputTarget ? this.platformInputTarget.value.trim() : ''
    const curQty = this.hasQtyInputTarget ? this.qtyInputTarget.value.trim() : ''
    const valNum = this.hasValueInputTarget ? this.parseAmount(this.valueInputTarget.value) : 0
    const costNum = this.hasCostInputTarget ? this.parseAmount(this.costInputTarget.value) : 0
    const pnl = valNum - costNum
    const roi = (costNum > 0) ? ((pnl / costNum) * 100).toFixed(1) : '0.0'
    const isProfit = pnl >= 0

    if (this.hasNamePreviewTarget) this.namePreviewTarget.textContent = curName || 'Asset / Ticker Name'
    if (this.hasPlatformPreviewTarget) this.platformPreviewTarget.textContent = 'Platform: ' + (curPlatform || 'Not Specified')
    if (this.hasUnitsPreviewTarget) this.unitsPreviewTarget.textContent = curQty ? ('• ' + curQty + ' Units') : '• 0 Units'
    if (this.hasValuationPreviewTarget) this.valuationPreviewTarget.textContent = this.formatRupiah(valNum)
    if (this.hasCostPreviewTarget) this.costPreviewTarget.textContent = this.formatRupiah(costNum)

    if (this.hasPnlBadgeTarget) {
      this.pnlBadgeTarget.className = 'ft-pill ' + (isProfit ? 'ft-pill-growth' : 'ft-pill-risk') + ' fs-9'
      const pnlFormatted = (isProfit ? '+' : '') + this.formatRupiah(pnl)
      const roiFormatted = (isProfit ? '+' : '') + roi + '%'
      this.pnlBadgeTarget.textContent = roiFormatted + ' (' + pnlFormatted + ')'
    }

    if (this.hasCardPreviewTarget) {
      this.cardPreviewTarget.style.borderLeftColor = isProfit ? 'var(--ft-growth)' : 'var(--ft-risk)'
    }
  }

  selectAssetClass(event) {
    const btn = event.currentTarget
    const key = btn.getAttribute('data-key')
    const label = btn.getAttribute('data-label')
    const icon = btn.getAttribute('data-icon')
    const color = btn.getAttribute('data-color')

    this.assetClassBtnTargets.forEach(b => {
      b.style.backgroundColor = 'var(--ft-surface-low)'
      b.style.borderColor = 'var(--ft-border)'
      b.style.color = 'var(--ft-text-primary)'
      b.classList.remove('active-asset-class')
    })

    btn.style.backgroundColor = `${color}15`
    btn.style.borderColor = color
    btn.style.color = color
    btn.classList.add('active-asset-class')

    if (this.hasTypeSelectTarget) {
      this.typeSelectTarget.value = key
      this.typeSelectTarget.dispatchEvent(new Event('change', { bubbles: true }))
    }

    if (this.hasTypeBadgeTarget) {
      this.typeBadgeTarget.textContent = label
      this.typeBadgeTarget.style.color = color
    }
    if (this.hasIconGlyphTarget) this.iconGlyphTarget.textContent = icon
    if (this.hasIconBoxTarget) {
      this.iconBoxTarget.style.color = color
      this.iconBoxTarget.style.backgroundColor = `${color}15`
    }
  }

  applyPreset(event) {
    const val = event.currentTarget.getAttribute('data-name')
    const tKey = event.currentTarget.getAttribute('data-type')
    if (this.hasNameInputTarget && val) {
      this.nameInputTarget.value = val
    }
    if (tKey) {
      const matchBtn = this.assetClassBtnTargets.find(b => b.getAttribute('data-key') === tKey)
      if (matchBtn) matchBtn.click()
    }
    this.updateLivePreview()
  }

  applyCost(event) {
    const amt = event.currentTarget.getAttribute('data-amount')
    if (this.hasCostInputTarget && amt) {
      this.costInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.costInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    }
    if (this.hasValueInputTarget && (!this.valueInputTarget.value || this.parseAmount(this.valueInputTarget.value) === 0)) {
      this.valueInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.valueInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    }
    this.updateLivePreview()
  }
}
