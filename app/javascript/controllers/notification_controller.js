import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "formNotification", "bulkAction" ]

  bulkNotification(elm) {
    $(this.bulkActionTarget).val($(elm.target).data('bulk-action'))
    this.form.submit()
  }

  get form() {
    return $(this.formNotificationTarget)
  }
}
