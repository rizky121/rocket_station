// app/javascript/application.js
import { Turbo } from "@hotwired/turbo-rails"
import Rails from "@rails/ujs"
import Swal from "sweetalert2"
import "vendor/js/initialize"
import "vendor/js/plugin"
import "vendor/js/component"
import "vendor/js/custom"
import "vendor/js/layout"
import "controllers"

Rails.start()
window.Rails = Rails
window.Swal = Swal
window.Turbo = Turbo

// Standardized SweetAlert2 Confirmation Dialog for Turbo Actions
Turbo.setConfirmMethod((message, element) => {
  return new Promise((resolve) => {
    Swal.fire({
      title: element?.getAttribute('data-swal-title') || 'Are you sure?',
      html: `<div class="fs-7 mt-1" style="color: var(--ft-text-secondary);">${message}</div>`,
      icon: 'warning',
      showCancelButton: true,
      confirmButtonText: element?.getAttribute('data-swal-confirm-btn') || 'Yes, proceed',
      cancelButtonText: 'Cancel',
      customClass: {
        popup: 'ft-swal-popup',
        title: 'font-heading fs-4 fw-bold',
        actions: 'ft-swal-actions',
        confirmButton: 'btn btn-danger px-4 py-2 rounded-3 fs-8 m-0',
        cancelButton: 'ft-pill ft-pill-neutral px-4 py-2 border-0 fs-8 m-0'
      },
      buttonsStyling: false
    }).then((result) => {
      resolve(result.isConfirmed)
    })
  })
})

// Auto-initialize Bootstrap Tooltips on Turbo Navigation
function initBootstrapTooltips() {
  if (window.bootstrap && window.bootstrap.Tooltip) {
    document.querySelectorAll('.tooltip').forEach(el => el.remove())
    document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach((el) => {
      new window.bootstrap.Tooltip(el)
    })
  }
}

document.addEventListener("turbo:load", initBootstrapTooltips)
document.addEventListener("turbo:render", initBootstrapTooltips)
document.addEventListener("DOMContentLoaded", initBootstrapTooltips)
