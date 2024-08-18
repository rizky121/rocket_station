"use strict";

import KTUtil from "vendor/js/components/util";
import toastr from "toastr";

toastr.options = {
  "closeButton": true,
  "debug": false,
  "newestOnTop": false,
  "progressBar": true,
  "positionClass": "toastr-top-right",
  "preventDuplicates": false,
  "onclick": null,
  "showDuration": "200",
  "hideDuration": "1000",
  "timeOut": "5000",
  "extendedTimeOut": "1000",
  "showEasing": "swing",
  "hideEasing": "linear",
  "showMethod": "fadeIn",
  "hideMethod": "fadeOut"
};

KTUtil.onDOMContentLoaded(function () {
  let alertMessage = $("#toast-alert").text();
  let noticeMessage = $("#toast-notice").text();

  if (alertMessage != "") {
    toastr.error(alertMessage, "<span class='fw-bold text-light'>Alert</span>");
  }

  if (noticeMessage != "") {
    toastr.success(noticeMessage, "<span class='fw-bold text-light'>Notice</span>");
  }
});
