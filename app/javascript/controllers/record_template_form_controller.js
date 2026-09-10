import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "btnExpense", "btnIncome", "radioExpense", "radioIncome",
    "expenseGroup", "incomeGroup", "amountInput",
    "recurringSwitch", "recurringSettings"
  ]

  connect() {
    this.syncType()
    this.toggleRecurring()
  }

  selectType(event) {
    if (event) {
      event.preventDefault()
      event.stopPropagation()
    }
    const type = event.currentTarget.getAttribute('data-type')
    this.setType(type)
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

  toggleRecurring() {
    if (this.hasRecurringSwitchTarget && this.hasRecurringSettingsTarget) {
      this.recurringSettingsTarget.style.display = this.recurringSwitchTarget.checked ? 'flex' : 'none'
    }
  }
}
