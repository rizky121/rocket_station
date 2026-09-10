import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="smart-defaults"
export default class extends Controller {
  static targets = [ "amountInput", "categoryInput", "accountInput", "descriptionInput" ]
  
  connect() {
    this.applyTimeOfDayCategory()
  }

  // Quick amount preset chip click handler
  setAmount(event) {
    event.preventDefault()
    if (!this.hasAmountInputTarget) return
    
    const amount = event.currentTarget.dataset.amount
    this.amountInputTarget.value = amount
    
    // Trigger currency input and preview controllers
    this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
    this.amountInputTarget.dispatchEvent(new Event('change', { bubbles: true }))
  }

  // Quick budget envelope chip click handler (Plannings)
  setEnvelope(event) {
    event.preventDefault()
    const btn = event.currentTarget
    const name = btn.dataset.name
    const category = btn.dataset.category
    const amount = btn.dataset.amount

    // 1. Ensure expense type is active
    this.togglePlanningType({ currentTarget: { dataset: { type: 'expense' } } })

    // 2. Set Plan Name
    const nameInput = this.element.querySelector('#planning_name_input, input[name*="name"]')
    if (name && nameInput) {
      nameInput.value = name
      nameInput.dispatchEvent(new Event('input', { bubbles: true }))
    }

    // 3. Set Expense Category
    const catSelect = this.element.querySelector('#planning_expense_category, select[name*="expense_category"]')
    if (category && catSelect) {
      catSelect.value = category
      catSelect.dispatchEvent(new Event('change', { bubbles: true }))
      if (window.jQuery && $(catSelect).data('select2')) {
        $(catSelect).val(category).trigger('change')
      }
    }

    // 4. Set Amount
    if (amount && this.hasAmountInputTarget) {
      this.amountInputTarget.value = amount
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      this.amountInputTarget.dispatchEvent(new Event('change', { bubbles: true }))
    }
  }

  // Toggle Planning Type (Expense Budget vs Income Target)
  togglePlanningType(event) {
    const type = event.currentTarget.dataset.type
    if (!type) return

    const radio = this.element.querySelector(`input[type="radio"][value="${type}"]`)
    if (radio) {
      radio.checked = true
      radio.dispatchEvent(new Event('change', { bubbles: true }))
    }

    const btnExpense = this.element.querySelector('#btn_planning_expense')
    const btnIncome = this.element.querySelector('#btn_planning_income')
    if (btnExpense) {
      btnExpense.className = 'ft-pill ft-type-btn cursor-pointer mb-0 px-4 py-2 d-inline-flex align-items-center gap-2 ' + (type === 'expense' ? 'active-expense' : 'ft-pill-neutral')
    }
    if (btnIncome) {
      btnIncome.className = 'ft-pill ft-type-btn cursor-pointer mb-0 px-4 py-2 d-inline-flex align-items-center gap-2 ' + (type === 'income' ? 'active-income' : 'ft-pill-neutral')
    }

    const incomeGroup = this.element.querySelector('#planning_income_category_group')
    const expenseGroup = this.element.querySelector('#planning_expense_category_group')
    if (incomeGroup) incomeGroup.style.display = (type === 'income') ? 'block' : 'none'
    if (expenseGroup) expenseGroup.style.display = (type === 'expense') ? 'block' : 'none'

    if (this.hasAmountInputTarget) {
      this.amountInputTarget.classList.remove('ft-text-growth', 'ft-text-risk', 'ft-text-primary')
      this.amountInputTarget.classList.add(type === 'income' ? 'ft-text-growth' : (type === 'transfer' ? 'ft-text-primary' : 'ft-text-risk'))
      this.amountInputTarget.style.color = (type === 'income') ? 'var(--ft-growth)' : (type === 'transfer' ? 'var(--ft-primary)' : 'var(--ft-risk)')
    }
  }

  // Apply template values directly through Stimulus
  applyTemplate(event) {
    const select = event.currentTarget
    const option = select.options[select.selectedIndex]
    if (!option || !option.value) return

    const type = option.getAttribute('data-type')
    const amount = option.getAttribute('data-amount')
    const category = option.getAttribute('data-category')
    const desc = option.getAttribute('data-description')
    const accId = option.getAttribute('data-account-id')

    // 1. Toggle Type (Expense, Income, Transfer)
    if (type) {
      const radio = this.element.querySelector(`input[type="radio"][value="${type}"]`) || 
                    document.getElementById(`modal_record_type_${type}`) ||
                    document.getElementById(`record_record_type_${type}`)
      if (radio) {
        radio.checked = true
        radio.dispatchEvent(new Event('change', { bubbles: true }))
      }
    }

    // 2. Set Amount
    if (amount && this.hasAmountInputTarget) {
      this.amountInputTarget.value = amount
      this.amountInputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      this.amountInputTarget.dispatchEvent(new Event('change', { bubbles: true }))
    }

    // 3. Set Account
    if (accId) {
      const accSelect = this.element.querySelector('#modal_record_account_id, #record_account_id, select[name*="account_id"]')
      if (accSelect) {
        accSelect.value = accId
        accSelect.dispatchEvent(new Event('change', { bubbles: true }))
        if (window.jQuery && $(accSelect).data('select2')) {
          $(accSelect).val(accId).trigger('change')
        }
      }
    }

    // 4. Set Category
    if (category) {
      const catSelects = this.element.querySelectorAll('#modal_record_expense_category, #modal_record_income_category, #record_expense_category, #record_income_category, select[name*="expense_category"], select[name*="income_category"]')
      catSelects.forEach(catSelect => {
        catSelect.value = category
        catSelect.dispatchEvent(new Event('change', { bubbles: true }))
        if (window.jQuery && $(catSelect).data('select2')) {
          $(catSelect).val(category).trigger('change')
        }
      })
    }

    // 5. Set Description
    if (desc) {
      const descInput = this.element.querySelector('#modal_record_description, #record_description, textarea[name*="description"]')
      if (descInput) {
        descInput.value = desc
        descInput.dispatchEvent(new Event('input', { bubbles: true }))
      }
    }
  }

  // Smart heuristic based on time of day for empty forms
  applyTimeOfDayCategory() {
    if (!this.hasCategoryInputTarget || this.categoryInputTarget.value !== "") return

    const hour = new Date().getHours()
    let suggestedCategory = ""
    
    if (hour >= 6 && hour < 10) {
      suggestedCategory = "transportation"
    } else if (hour >= 11 && hour < 14) {
      suggestedCategory = "food_beverage"
    } else if (hour >= 17 && hour < 21) {
      suggestedCategory = "food_beverage"
    }
    
    if (suggestedCategory !== "") {
      this.categoryInputTarget.value = suggestedCategory
      this.categoryInputTarget.dispatchEvent(new Event('change', { bubbles: true }))
    }
  }
}
