import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  inputRequiring() {
    if ($(this.element).find('.checkbox-url').is(':checked')) {
      $(this.element).find('.resource-attachment').addClass('d-none');
      $(this.element).find('.resource-attachment').find('input').attr('disabled', true);
      $(this.element).find('.resource-url').removeClass('d-none');
      $(this.element).find('.resource-url').find('input').attr('disabled', false);
    } else {
      $(this.element).find('.resource-attachment').removeClass('d-none');
      $(this.element).find('.resource-attachment').find('input').attr('disabled', false);
      $(this.element).find('.resource-url').addClass('d-none');
      $(this.element).find('.resource-url').find('input').attr('disabled', true);
    }
  }
}
