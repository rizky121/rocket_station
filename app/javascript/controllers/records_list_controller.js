import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "selectAll", "rowCheckbox", "bulkActionBar", "selectedCountText",
    "bulkForm", "selectedIdsContainer"
  ]

  static values = {
    bulkDeleteUrl: String,
    bulkExportUrl: String
  }

  connect() {
    this.updateBulkActionBar()
  }

  toggleSelectAll() {
    if (!this.hasSelectAllTarget) return
    const isChecked = this.selectAllTarget.checked
    this.rowCheckboxTargets.forEach(cb => {
      cb.checked = isChecked
    })
    this.updateBulkActionBar()
  }

  toggleRow() {
    if (this.hasSelectAllTarget && this.rowCheckboxTargets.length > 0) {
      const allChecked = this.rowCheckboxTargets.every(cb => cb.checked)
      this.selectAllTarget.checked = allChecked
    }
    this.updateBulkActionBar()
  }

  updateBulkActionBar() {
    const checkedBoxes = this.rowCheckboxTargets.filter(cb => cb.checked)
    const count = checkedBoxes.length

    if (this.hasBulkActionBarTarget) {
      if (count > 0) {
        this.bulkActionBarTarget.classList.remove('d-none')
        this.bulkActionBarTarget.classList.add('d-flex')
      } else {
        this.bulkActionBarTarget.classList.add('d-none')
        this.bulkActionBarTarget.classList.remove('d-flex')
      }
    }

    if (this.hasSelectedCountTextTarget) {
      this.selectedCountTextTarget.textContent = `${count} ${count === 1 ? 'transaction' : 'transactions'} selected`
    }
  }

  populateSelectedIds() {
    if (!this.hasSelectedIdsContainerTarget) return
    this.selectedIdsContainerTarget.innerHTML = ''
    this.rowCheckboxTargets.filter(cb => cb.checked).forEach(cb => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = 'record_ids[]'
      input.value = cb.value
      this.selectedIdsContainerTarget.appendChild(input)
    })
  }

  bulkDelete(event) {
    event.preventDefault()
    const count = this.rowCheckboxTargets.filter(cb => cb.checked).length
    if (count === 0 || !this.hasBulkFormTarget) return

    const message = `Are you sure you want to delete ${count} selected ${count === 1 ? 'transaction' : 'transactions'}?`
    const url = this.bulkDeleteUrlValue

    if (window.Swal) {
      window.Swal.fire({
        title: 'Confirm Bulk Deletion',
        text: message,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Yes, Delete',
        cancelButtonText: 'Cancel',
        customClass: {
          confirmButton: 'btn btn-danger px-4 py-2 me-2',
          cancelButton: 'btn btn-secondary px-4 py-2'
        },
        buttonsStyling: false
      }).then((result) => {
        if (result.isConfirmed) {
          this.populateSelectedIds()
          this.bulkFormTarget.action = url
          this.bulkFormTarget.submit()
        }
      })
    } else if (confirm(message)) {
      this.populateSelectedIds()
      this.bulkFormTarget.action = url
      this.bulkFormTarget.submit()
    }
  }

  bulkExport(event) {
    event.preventDefault()
    if (!this.hasBulkFormTarget) return
    this.populateSelectedIds()
    this.bulkFormTarget.action = this.bulkExportUrlValue
    this.bulkFormTarget.submit()
  }
}
