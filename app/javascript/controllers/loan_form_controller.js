import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "nameInput", "principalInput", "paidInput", "interestInput", "dueInput",
    "radioReceived", "radioGiven", "cardReceived", "cardGiven",
    "cardPreview", "namePreview", "typeBadge", "iconBox", "iconGlyph",
    "principalPreview", "paidPreview", "outstandingPreview", "progressBar",
    "interestPreview", "duePreview"
  ]

  connect() {
    this.updateDirection()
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

  updateDirection() {
    const isRec = this.hasRadioReceivedTarget && this.radioReceivedTarget.checked
    const dirColor = isRec ? 'var(--ft-risk)' : 'var(--ft-growth)'
    const dirBg = isRec ? 'var(--ft-risk-light)' : 'var(--ft-growth-light)'

    if (this.hasCardReceivedTarget) {
      this.cardReceivedTarget.style.borderColor = isRec ? 'var(--ft-risk)' : 'var(--ft-border)'
    }
    if (this.hasCardGivenTarget) {
      this.cardGivenTarget.style.borderColor = !isRec ? 'var(--ft-growth)' : 'var(--ft-border)'
    }

    if (this.hasCardPreviewTarget) this.cardPreviewTarget.style.borderLeft = `4px solid ${dirColor}`
    if (this.hasIconBoxTarget) {
      this.iconBoxTarget.style.backgroundColor = dirBg
      this.iconBoxTarget.style.color = dirColor
    }
    if (this.hasIconGlyphTarget) {
      this.iconGlyphTarget.textContent = isRec ? 'credit_card' : 'handshake'
    }
    if (this.hasTypeBadgeTarget) {
      this.typeBadgeTarget.className = 'ft-pill ' + (isRec ? 'ft-pill-risk' : 'ft-pill-growth') + ' fs-9'
      this.typeBadgeTarget.textContent = isRec ? 'Debt (You Owe)' : 'Receivable (Owed to You)'
    }
    if (this.hasOutstandingPreviewTarget) this.outstandingPreviewTarget.style.color = dirColor
    if (this.hasProgressBarTarget) this.progressBarTarget.style.backgroundColor = dirColor
    if (this.hasPrincipalInputTarget) this.principalInputTarget.style.color = dirColor
  }

  updateLivePreview() {
    const curName = this.hasNameInputTarget ? this.nameInputTarget.value.trim() : ''
    const pNum = this.hasPrincipalInputTarget ? this.parseAmount(this.principalInputTarget.value) : 0
    const paidNum = this.hasPaidInputTarget ? this.parseAmount(this.paidInputTarget.value) : 0
    const outNum = Math.max(pNum - paidNum, 0)
    const curInterest = this.hasInterestInputTarget ? this.interestInputTarget.value.trim() : ''
    const curDue = this.hasDueInputTarget ? this.dueInputTarget.value.trim() : ''

    if (this.hasNamePreviewTarget) this.namePreviewTarget.textContent = curName || 'Counterparty Name'
    if (this.hasPrincipalPreviewTarget) this.principalPreviewTarget.textContent = this.formatRupiah(pNum)
    if (this.hasPaidPreviewTarget) this.paidPreviewTarget.textContent = this.formatRupiah(paidNum)
    if (this.hasOutstandingPreviewTarget) this.outstandingPreviewTarget.textContent = this.formatRupiah(outNum)

    const pct = (pNum > 0) ? Math.min(Math.round((paidNum / pNum) * 100), 100) : 0
    if (this.hasProgressBarTarget) this.progressBarTarget.style.width = pct + '%'

    if (this.hasInterestPreviewTarget) {
      this.interestPreviewTarget.textContent = curInterest ? (`Interest: ${curInterest}% p.a.`) : 'Interest: 0% (No Interest)'
    }
    if (this.hasDuePreviewTarget) {
      this.duePreviewTarget.textContent = curDue ? (`• Due ${curDue}`) : '• No due date'
    }
  }

  changeDirection() {
    this.updateDirection()
    this.updateLivePreview()
  }

  applyPreset(event) {
    const val = event.currentTarget.getAttribute('data-name')
    if (this.hasNameInputTarget && val) {
      this.nameInputTarget.value = val
      this.updateLivePreview()
    }
  }

  applyAmount(event) {
    const amt = event.currentTarget.getAttribute('data-amount')
    if (this.hasPrincipalInputTarget && amt) {
      this.principalInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.principalInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      this.updateLivePreview()
    }
  }
}
