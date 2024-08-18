"use strict";

function initSubmitButton() {
  $('body').on('submit', '.form', function(){
    var submitButton = document.querySelector('button[type="submit"]');
    submitButton.setAttribute('data-kt-indicator', 'on');
    submitButton.disabled = true;
  });
}

KTUtil.onDOMContentLoaded(function () {
  initSubmitButton();
});
