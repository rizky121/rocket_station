import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "button", "icon", "label", "badge" ]
  static values = {
    url: String
  }

  connect() {
    this.updateUI(this.isMasked())
  }

  isMasked() {
    return document.body.classList.contains('ft-amounts-masked') || document.body.getAttribute('data-finance-masked') === 'true'
  }

  toggle(event) {
    if (event) event.preventDefault()

    const willBeMasked = !this.isMasked()

    // 1. Instantly update DOM classes & attributes for 0ms lag
    if (willBeMasked) {
      document.body.classList.add('ft-amounts-masked')
      document.body.setAttribute('data-finance-masked', 'true')
    } else {
      document.body.classList.remove('ft-amounts-masked')
      document.body.setAttribute('data-finance-masked', 'false')
    }

    // 2. Update toggle button visuals
    this.updateUI(willBeMasked)

    // 3. Persist state to session on Rails backend
    const url = this.urlValue || (this.hasButtonTarget && this.buttonTarget.getAttribute('data-toggle-url'))
    if (url) {
      const csrfToken = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
      fetch(url, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-CSRF-Token': csrfToken || ''
        }
      }).catch(err => {
        console.error('Failed to persist amount masking state:', err)
      })
    }
  }

  updateUI(masked) {
    if (this.hasIconTarget) {
      this.iconTarget.textContent = masked ? 'visibility_off' : 'visibility'
    }

    if (this.hasLabelTarget) {
      this.labelTarget.textContent = masked ? 'Amounts Hidden' : 'Hide Amounts'
    }

    if (this.hasBadgeTarget) {
      this.badgeTarget.textContent = masked ? 'Private' : 'Show'
      this.badgeTarget.style.backgroundColor = masked ? 'var(--ft-warning-light)' : 'var(--ft-surface-low)'
      this.badgeTarget.style.color = masked ? 'var(--ft-warning-text)' : 'var(--ft-text-secondary)'
    }

    if (this.hasButtonTarget) {
      this.buttonTarget.classList.toggle('active', masked)
    }
  }
}
