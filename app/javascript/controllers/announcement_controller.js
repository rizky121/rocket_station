import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggleSubmitFormButton() {
    let publishToggle = $(event.currentTarget)
    let submitButton  = $('.btn-submit')

    if (!this.isNewRecord) {
      if (!publishToggle.is(':checked') && this.isPublished) {
        submitButton.attr('disabled', false)
      } else if (publishToggle.is(':checked') && this.isPublished) {
        submitButton.attr('disabled', true)
      }
    }
  }

  get isPublished() {
    return ('true' === this.data.get('isPublished'))
  }

  get isNewRecord() {
    return ('true' === this.data.get('isNewRecord'))
  } 
}
