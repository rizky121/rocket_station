// app/javascript/controllers/dropdown_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "button"]

  connect() {
    this.boundClose = this.closeOnOutsideClick.bind(this)
  }

  toggle(e) {
    if (e) {
      e.preventDefault()
      e.stopPropagation()
    }

    const menu = this.hasMenuTarget ? this.menuTarget : this.element.querySelector(".dropdown-menu")
    if (!menu) return

    const isShown = menu.classList.contains("show")

    // Close all other open dropdowns first
    document.querySelectorAll(".dropdown-menu.show").forEach((el) => {
      if (el !== menu) el.classList.remove("show")
    })

    if (isShown) {
      this.close(menu)
    } else {
      this.open(menu)
    }
  }

  open(menu) {
    menu.classList.add("show")
    document.addEventListener("click", this.boundClose)
  }

  close(menu) {
    menu.classList.remove("show")
    document.removeEventListener("click", this.boundClose)
  }

  closeOnOutsideClick(e) {
    if (!this.element.contains(e.target)) {
      const menu = this.hasMenuTarget ? this.menuTarget : this.element.querySelector(".dropdown-menu")
      if (menu) this.close(menu)
    }
  }

  disconnect() {
    document.removeEventListener("click", this.boundClose)
  }
}
