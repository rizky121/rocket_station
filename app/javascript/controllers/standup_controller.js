import Quill from "quill";
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "description"
  ]

  generateStandup() {
    var folderName, taskName, editorValue;
    var standupDetail = "";

    let elm = document.getElementsByClassName('input-standup-description')[0];
    let quill = Quill.find(elm);

    $.each($(".tick-task-item"), function(_i, input) {
      if ($(input).is(":checked")) {
        folderName = $(input).data("folder-name");
        taskName = $(input).data("task-name");
        standupDetail += `${folderName} - ${taskName}\n`

      }
    })
    quill.setText(standupDetail);

    editorValue = $(elm).find(".ql-editor").html();
    $(this.descriptionTarget).val(editorValue);
  }
}
