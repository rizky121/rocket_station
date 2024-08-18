import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    url: String
  }
  static targets = [ "language" ]

  connect() {
    $(this.languageTarget).on('select2:select', function() {
      let event = new Event('change', { bubbles: true })
      this.dispatchEvent(event);
    })
  }

  languageSelection() {
    let url = this.urlValue + '?' + $.param({ language: $(this.languageTarget).val() })

    $.ajax(
      {
        url: url,
        method: 'get',
        dataType: 'script',
      }
    )
  }
}
