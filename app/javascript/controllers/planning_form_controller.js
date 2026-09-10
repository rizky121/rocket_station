import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "btnExpense", "btnIncome", "radioExpense", "radioIncome",
    "expenseGroup", "incomeGroup", "amountInput", "nameInput",
    "expenseCategory", "incomeCategory", "benchmarkOutput"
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
    const isIncome = (type === 'income')
    if (this.hasRadioIncomeTarget) this.radioIncomeTarget.checked = isIncome
    if (this.hasRadioExpenseTarget) this.radioExpenseTarget.checked = !isIncome
    this.syncType()
  }

  syncType() {
    const isIncome = this.hasRadioIncomeTarget && this.radioIncomeTarget.checked

    if (this.hasBtnExpenseTarget) {
      this.btnExpenseTarget.classList.toggle('active-expense', !isIncome)
      this.btnExpenseTarget.classList.toggle('ft-pill-neutral', isIncome)
    }
    if (this.hasBtnIncomeTarget) {
      this.btnIncomeTarget.classList.toggle('active-income', isIncome)
      this.btnIncomeTarget.classList.toggle('ft-pill-neutral', !isIncome)
    }

    if (this.hasExpenseGroupTarget) {
      this.expenseGroupTarget.style.display = isIncome ? 'none' : 'block'
    }
    if (this.hasIncomeGroupTarget) {
      this.incomeGroupTarget.style.display = isIncome ? 'block' : 'none'
    }

    if (this.hasAmountInputTarget) {
      this.amountInputTarget.classList.remove('ft-text-growth', 'ft-text-risk')
      this.amountInputTarget.classList.add(isIncome ? 'ft-text-growth' : 'ft-text-risk')
      this.amountInputTarget.style.color = isIncome ? 'var(--ft-growth)' : 'var(--ft-risk)'
    }
  }

  setEnvelope(event) {
    if (event) event.preventDefault()
    const name = event.currentTarget.getAttribute('data-name')
    const cat = event.currentTarget.getAttribute('data-category')
    const amt = event.currentTarget.getAttribute('data-amount')

    this.setType('expense')

    if (name && this.hasNameInputTarget) this.nameInputTarget.value = name
    if (cat && this.hasExpenseCategoryTarget) {
      this.expenseCategoryTarget.value = cat
      if (window.$ && $(this.expenseCategoryTarget).data('select2')) {
        $(this.expenseCategoryTarget).val(cat).trigger('change')
      }
    }
    if (amt && this.hasAmountInputTarget) {
      this.amountInputTarget.value = parseInt(amt, 10).toLocaleString('id-ID')
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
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

  applyBenchmark(event) {
    if (event) event.preventDefault()
    const pct = parseInt(event.currentTarget.getAttribute('data-percentage'), 10)
    const baseline = parseInt(event.currentTarget.getAttribute('data-baseline'), 10)
    if (baseline > 0 && pct > 0 && this.hasAmountInputTarget) {
      const computed = Math.round((baseline * pct) / 100)
      this.amountInputTarget.value = computed.toLocaleString('id-ID')
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    }
  }
}
