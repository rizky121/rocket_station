import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "nameInput", "typeSelect", "iconSelect", "balanceInput", "colorInput",
    "cardPreview", "namePreview", "typePreview", "iconBox", "iconSymbol", "balancePreview",
    "colorChip"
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
    const curType = this.hasTypeSelectTarget ? this.typeSelectTarget.value : 'bank'
    const curColor = this.hasColorInputTarget && this.colorInputTarget.value ? this.colorInputTarget.value : '#2563EB'
    const curIcon = this.hasIconSelectTarget ? this.iconSelectTarget.value : 'account_balance'
    const curBalance = this.hasBalanceInputTarget ? this.parseAmount(this.balanceInputTarget.value) : 0

    if (this.hasNamePreviewTarget) this.namePreviewTarget.textContent = curName || 'Account Name'
    if (this.hasTypePreviewTarget) this.typePreviewTarget.textContent = (curType || 'bank').replace('_', ' ').toUpperCase()
    if (this.hasIconSymbolTarget) this.iconSymbolTarget.textContent = curIcon || 'account_balance'
    if (this.hasCardPreviewTarget) this.cardPreviewTarget.style.borderLeftColor = curColor

    if (this.hasIconBoxTarget) {
      this.iconBoxTarget.style.backgroundColor = `${curColor}15`
      this.iconBoxTarget.style.color = curColor
    }
    if (this.hasBalancePreviewTarget) {
      this.balancePreviewTarget.textContent = this.formatRupiah(curBalance)
    }
  }

  selectColor(event) {
    const chip = event.currentTarget
    const color = chip.getAttribute('data-color')
    if (!color) return

    if (this.hasColorInputTarget) this.colorInputTarget.value = color

    this.colorChipTargets.forEach(c => {
      c.style.border = '2px solid transparent'
      c.style.boxShadow = 'none'
    })

    chip.style.border = '2px solid #ffffff'
    chip.style.boxShadow = `0 0 0 2px ${color}`

    this.updateLivePreview()
  }

  applyPreset(event) {
    const name = event.currentTarget.getAttribute('data-name')
    const type = event.currentTarget.getAttribute('data-type')
    const color = event.currentTarget.getAttribute('data-color')
    const icon = event.currentTarget.getAttribute('data-icon')

    if (name && this.hasNameInputTarget) this.nameInputTarget.value = name
    if (type && this.hasTypeSelectTarget) {
      this.typeSelectTarget.value = type
      if (window.$ && $(this.typeSelectTarget).data('select2')) {
        $(this.typeSelectTarget).val(type).trigger('change')
      }
    }
    if (icon && this.hasIconSelectTarget) {
      this.iconSelectTarget.value = icon
      if (window.$ && $(this.iconSelectTarget).data('select2')) {
        $(this.iconSelectTarget).val(icon).trigger('change')
      }
    }
    if (color) {
      const matchChip = this.colorChipTargets.find(c => c.getAttribute('data-color') === color)
      if (matchChip) matchChip.click()
    }
    this.updateLivePreview()
  }
}
