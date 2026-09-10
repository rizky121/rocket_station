import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "btnExpense", "btnIncome", "btnTransfer",
    "radioExpense", "radioIncome", "radioTransfer",
    "expenseGroup", "incomeGroup", "transferGroup",
    "amountInput", "recordedAtInput", "dateLabel", "bulkBadge", "dateHint",
    "templateSelect", "incomeSelect", "expenseSelect", "accountSelect", "descInput"
  ]

  connect() {
    this.syncType()
  }

  selectType(event) {
    if (event) {
      event.preventDefault()
      event.stopPropagation()
    }
    const type = event.currentTarget.getAttribute('data-type')
    this.setType(type)
  }

  typeChanged(event) {
    if (event && event.target) {
      this.setType(event.target.value)
    }
  }

  setType(type) {
    if (!type) type = 'expense'
    if (this.hasRadioExpenseTarget) this.radioExpenseTarget.checked = (type === 'expense')
    if (this.hasRadioIncomeTarget) this.radioIncomeTarget.checked = (type === 'income')
    if (this.hasRadioTransferTarget) this.radioTransferTarget.checked = (type === 'transfer')
    this.syncType()
  }

  syncType() {
    let type = 'expense'
    if (this.hasRadioIncomeTarget && this.radioIncomeTarget.checked) type = 'income'
    if (this.hasRadioTransferTarget && this.radioTransferTarget.checked) type = 'transfer'

    if (this.hasBtnExpenseTarget) {
      this.btnExpenseTarget.classList.toggle('active-expense', type === 'expense')
      this.btnExpenseTarget.classList.toggle('ft-pill-neutral', type !== 'expense')
    }
    if (this.hasBtnIncomeTarget) {
      this.btnIncomeTarget.classList.toggle('active-income', type === 'income')
      this.btnIncomeTarget.classList.toggle('ft-pill-neutral', type !== 'income')
    }
    if (this.hasBtnTransferTarget) {
      this.btnTransferTarget.classList.toggle('active-transfer', type === 'transfer')
      this.btnTransferTarget.classList.toggle('ft-pill-neutral', type !== 'transfer')
    }

    if (this.hasIncomeGroupTarget) this.incomeGroupTarget.style.display = (type === 'income') ? 'block' : 'none'
    if (this.hasExpenseGroupTarget) this.expenseGroupTarget.style.display = (type === 'expense') ? 'block' : 'none'
    if (this.hasTransferGroupTarget) this.transferGroupTarget.style.display = (type === 'transfer') ? 'block' : 'none'

    if (this.hasAmountInputTarget) {
      this.amountInputTarget.classList.remove('ft-text-growth', 'ft-text-risk', 'ft-text-primary')
      if (type === 'income') {
        this.amountInputTarget.classList.add('ft-text-growth')
        this.amountInputTarget.style.color = 'var(--ft-growth)'
      } else if (type === 'expense') {
        this.amountInputTarget.classList.add('ft-text-risk')
        this.amountInputTarget.style.color = 'var(--ft-risk)'
      } else {
        this.amountInputTarget.classList.add('ft-text-primary')
        this.amountInputTarget.style.color = 'var(--ft-primary)'
      }
    }

    this.initDatePickerForType(type)
  }

  initDatePickerForType(type) {
    if (!this.hasRecordedAtInputTarget || !window.flatpickr) return
    const el = this.recordedAtInputTarget
    const isPersisted = el.getAttribute('data-is-persisted') === 'true'

    if (el._flatpickr) {
      el._flatpickr.destroy()
    }

    if (!isPersisted && (type === 'income' || type === 'expense')) {
      flatpickr(el, {
        mode: 'multiple',
        enableTime: false,
        dateFormat: 'Y-m-d',
        conjunction: ', ',
        altInput: true,
        altFormat: 'd M Y'
      })
      if (this.hasDateLabelTarget) this.dateLabelTarget.textContent = 'Transaction Date(s)'
      if (this.hasBulkBadgeTarget) this.bulkBadgeTarget.style.display = 'inline-block'
      if (this.hasDateHintTarget) this.dateHintTarget.style.display = 'block'
    } else {
      flatpickr(el, {
        mode: 'single',
        enableTime: true,
        dateFormat: 'Y-m-d H:i',
        altInput: true,
        altFormat: 'd M Y, H:i'
      })
      if (this.hasDateLabelTarget) this.dateLabelTarget.textContent = 'Date & Time'
      if (this.hasBulkBadgeTarget) this.bulkBadgeTarget.style.display = 'none'
      if (this.hasDateHintTarget) this.dateHintTarget.style.display = 'none'
    }
  }

  setAmount(event) {
    if (event) event.preventDefault()
    const amt = event.currentTarget.getAttribute('data-amount')
    if (amt && this.hasAmountInputTarget) {
      this.amountInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    }
  }

  applyTemplate(event) {
    const select = event.currentTarget
    const val = select.value
    if (!val) return

    const option = select.querySelector(`option[value="${val}"]`)
    if (!option) return

    const type = option.getAttribute('data-type')
    const amount = option.getAttribute('data-amount')
    const category = option.getAttribute('data-category')
    const accId = option.getAttribute('data-account-id')
    const desc = option.getAttribute('data-description')

    if (type) {
      this.setType(type)
    }

    if (amount && this.hasAmountInputTarget) {
      this.amountInputTarget.value = parseInt(amount, 10).toLocaleString('id-ID')
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    }

    if (category) {
      if (type === 'income' && this.hasIncomeSelectTarget) {
        this.incomeSelectTarget.value = category
        if (window.$ && $(this.incomeSelectTarget).data('select2')) $(this.incomeSelectTarget).val(category).trigger('change')
      } else if (type === 'expense' && this.hasExpenseSelectTarget) {
        this.expenseSelectTarget.value = category
        if (window.$ && $(this.expenseSelectTarget).data('select2')) $(this.expenseSelectTarget).val(category).trigger('change')
      }
    }

    if (accId && this.hasAccountSelectTarget) {
      this.accountSelectTarget.value = accId
      if (window.$ && $(this.accountSelectTarget).data('select2')) $(this.accountSelectTarget).val(accId).trigger('change')
    }

    if (desc && this.hasDescInputTarget) {
      this.descInputTarget.value = desc
    }
  }
}
