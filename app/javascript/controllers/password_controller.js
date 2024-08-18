import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "currentPassword", "password", "passwordConfirmation" ]

  checkChangePasswordField() {
    if ($(this.currentPasswordTarget).val() || $(this.passwordTarget).val() || $(this.passwordConfirmationTarget).val()) {
      $(this.currentPasswordTarget).attr('required', true)
      $(this.passwordTarget).attr('required', true)
      $(this.passwordConfirmationTarget).attr('required', true)
    } else {
      $(this.currentPasswordTarget).attr('required', false)
      $(this.passwordTarget).attr('required', false)
      $(this.passwordConfirmationTarget).attr('required', false)
    }
  }
}
