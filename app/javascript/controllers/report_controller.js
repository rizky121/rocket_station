import Quill from "quill";
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "description"
  ]

  generateReport() {
    var folderName, taskName, editorValue;
    var reportDetail = "";

    let elm = document.getElementsByClassName('input-report-description')[0];
    let quill = Quill.find(elm);

    $.each($(".tick-task-item"), function(_i, input) {
      if ($(input).is(":checked")) {
        folderName = $(input).data("folder-name");
        taskName = $(input).data("task-name");
        reportDetail += `${folderName} - ${taskName}\n`

      }
    })
    quill.setText(reportDetail);

    editorValue = $(elm).find(".ql-editor").html();
    $(this.descriptionTarget).val(editorValue);
  }
}
