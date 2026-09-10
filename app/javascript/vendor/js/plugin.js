import "@libs/custom/quill"
// import * as jqueryUi from "jquery-ui";
import * as FormValidation from "@libs/formvalidation/FormValidation.full"
import * as FormValidationBootstrap5 from "@libs/formvalidation/Bootstrap5.min"
import * as jkanban from "jkanban";
import * as Sortable from "sortablejs";
import Swal from "sweetalert2"
// import "vendor/js/plugins/jquery-ui/jquery-ui.min"
import "vendor/js/plugins/fslightbox/fslightbox.bundle"
import "vendor/js/plugins/select2/select2.full.min"
import "vendor/js/plugins/select2/select2.init"
// import "vendor/js/plugins/draggable/draggable.bundle"
import "jquery.repeater"
import Dropzone from "dropzone"

window.process = {
  env: {
      NODE_ENV: 'production'
  }
}
window.Swal = Swal
window.Dropzone = Dropzone