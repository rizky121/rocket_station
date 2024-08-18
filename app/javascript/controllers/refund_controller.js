import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values  = {
    other: String
  }
  static targets = [ "reason", "otherReason" ]

  connect() {
    $(this.reasonTarget).on('select2:select select2:unselect', function() {
      let event = new Event('change', { bubbles: true })
      this.dispatchEvent(event);
    })
  }

  checkReasonInput() {
    if ($(this.reasonTarget).val() == this.otherValue) {
      $(this.otherReasonTarget).removeClass('d-none')
      $(this.otherReasonTarget).attr('disabled', false)
    } else {
      $(this.otherReasonTarget).addClass('d-none')
      $(this.otherReasonTarget).attr('disabled', true)
    }
  }
}
