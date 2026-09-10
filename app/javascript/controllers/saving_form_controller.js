import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "nameInput", "targetInput", "currentInput", "accountSelect",
    "colorInput", "iconInput", "iconSearch",
    "cardPreview", "namePreview", "iconBox", "iconGlyph",
    "targetPreview", "currentPreview", "remainingPreview", "progressPercent",
    "progressBar", "accountPreview", "colorSwatch", "iconTile", "milestoneDot"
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
    const curTarget = this.hasTargetInputTarget ? this.parseAmount(this.targetInputTarget.value) : 0
    const curCurrent = this.hasCurrentInputTarget ? this.parseAmount(this.currentInputTarget.value) : 0
    const curColor = this.hasColorInputTarget && this.colorInputTarget.value ? this.colorInputTarget.value : '#10B981'
    const curIcon = this.hasIconInputTarget && this.iconInputTarget.value ? this.iconInputTarget.value : 'fa-solid fa-piggy-bank'
    const curAccount = this.hasAccountSelectTarget && this.accountSelectTarget.selectedIndex > 0
      ? this.accountSelectTarget.options[this.accountSelectTarget.selectedIndex].text
      : 'No account linked'

    // Name & Account
    if (this.hasNamePreviewTarget) this.namePreviewTarget.textContent = curName || 'Goal Name Preview'
    if (this.hasAccountPreviewTarget) this.accountPreviewTarget.textContent = curAccount

    // Numbers
    if (this.hasTargetPreviewTarget) this.targetPreviewTarget.textContent = this.formatRupiah(curTarget)
    if (this.hasCurrentPreviewTarget) this.currentPreviewTarget.textContent = this.formatRupiah(curCurrent)

    const remaining = Math.max(curTarget - curCurrent, 0)
    if (this.hasRemainingPreviewTarget) this.remainingPreviewTarget.textContent = this.formatRupiah(remaining)

    const pct = (curTarget > 0) ? Math.min(Math.floor((curCurrent / curTarget) * 100), 100) : 0
    if (this.hasProgressPercentTarget) {
      this.progressPercentTarget.textContent = pct + '%'
      this.progressPercentTarget.style.color = curColor
    }
    if (this.hasProgressBarTarget) {
      this.progressBarTarget.style.width = pct + '%'
      this.progressBarTarget.style.backgroundColor = curColor
    }

    // Colors & Borders
    if (this.hasCardPreviewTarget) {
      this.cardPreviewTarget.style.borderLeft = `4px solid ${curColor}`
    }
    if (this.hasIconBoxTarget) {
      this.iconBoxTarget.style.backgroundColor = `${curColor}15`
      this.iconBoxTarget.style.color = curColor
    }
    if (this.hasIconGlyphTarget) {
      this.iconGlyphTarget.className = curIcon
    }

    // Milestone Checkpoint Dots (25, 50, 75, 100)
    if (this.hasMilestoneDotTargets) {
      this.milestoneDotTargets.forEach(dot => {
        const mark = parseInt(dot.getAttribute('data-milestone'), 10)
        if (pct >= mark) {
          dot.style.backgroundColor = curColor
          dot.style.borderColor = '#FFFFFF'
        } else {
          dot.style.backgroundColor = 'var(--ft-surface-low)'
          dot.style.borderColor = 'var(--ft-border)'
        }
      })
    }
  }

  selectColor(event) {
    const swatch = event.currentTarget
    const color = swatch.getAttribute('data-color')
    if (!color) return

    if (this.hasColorInputTarget) this.colorInputTarget.value = color

    this.colorSwatchTargets.forEach(s => {
      s.classList.remove('selected-swatch')
      s.style.boxShadow = 'none'
      s.style.borderColor = 'transparent'
    })

    swatch.classList.add('selected-swatch')
    swatch.style.boxShadow = `0 0 0 2px var(--ft-surface), 0 0 0 4px ${color}`
    swatch.style.borderColor = color

    // Re-tint active icon tiles
    this.iconTileTargets.forEach(tile => {
      if (tile.classList.contains('selected-icon-tile')) {
        tile.style.borderColor = color
        tile.style.color = color
        tile.style.boxShadow = `0 0 0 2px ${color}30`
      }
    })

    this.updateLivePreview()
  }

  selectIcon(event) {
    const tile = event.currentTarget
    const iconClass = tile.getAttribute('data-icon')
    const curColor = this.hasColorInputTarget && this.colorInputTarget.value ? this.colorInputTarget.value : '#10B981'
    if (!iconClass) return

    if (this.hasIconInputTarget) this.iconInputTarget.value = iconClass

    this.iconTileTargets.forEach(t => {
      t.classList.remove('selected-icon-tile')
      t.style.borderColor = 'var(--ft-border)'
      t.style.color = 'var(--ft-text-primary)'
      t.style.boxShadow = 'none'
    })

    tile.classList.add('selected-icon-tile')
    tile.style.borderColor = curColor
    tile.style.color = curColor
    tile.style.boxShadow = `0 0 0 2px ${curColor}30`

    this.updateLivePreview()
  }

  searchIcons(event) {
    const query = event.target.value.toLowerCase().trim()
    this.iconTileTargets.forEach(tile => {
      const name = (tile.getAttribute('data-name') || '').toLowerCase()
      const category = (tile.getAttribute('data-category') || '').toLowerCase()
      const icon = (tile.getAttribute('data-icon') || '').toLowerCase()
      const isMatch = !query || name.includes(query) || category.includes(query) || icon.includes(query)
      tile.classList.toggle('d-none', !isMatch)
    })
  }
}
