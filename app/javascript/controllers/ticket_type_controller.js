import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  chechboxesRequiring() {
    $('[id=checkbox-language] input:checkbox').change(function() {
      if ($('[id=checkbox-language] input:checkbox:checked').length == 0) {
        $('[id=checkbox-language] input:checkbox').prop('required', true)
      } else {
        $('[id=checkbox-language] input:checkbox').prop('required', false)
      }
    }).change()
  }
}
