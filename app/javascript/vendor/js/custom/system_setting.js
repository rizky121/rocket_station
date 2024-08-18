"use strict";

function changeCompanyLogo(elm) {
  if ($(elm).val() == "") {
    $("#default-company-logo").show();
  } else {
    $("#default-company-logo").hide();
  }
  initRemoveCompanyLogo();
};

function initRemoveCompanyLogo() {
  $('span[data-kt-image-input-action="cancel"]').on('click', function() {
    changeCompanyLogo("#input-company-logo");
  });
  $('span[data-kt-image-input-action="remove"]').on('click', function() {
    changeCompanyLogo("#input-company-logo");
  });
};

function capitalize(text) {
  text = text.replace(/_/g, ' ');
  return text[0].toUpperCase() + text.slice(1);
};

function collectModalForm(formId, fieldId, pg) {
  var form          = $('#' + formId);
  var formSerialize = form.serializeArray();
  var obj           = {};
  var fieldHidden   = $('#' + fieldId);
  var id            = "#" + pg + "_details"
  var contentId     = id + " .content"

  // CLEAN HTML AND APPEND NEW VALUE
  $('.details_pg_flex').addClass('d-none')
  $(id).removeClass('d-none')
  $(contentId).html('')
  $.each(formSerialize, function(idx, elm){
    obj[elm.name] = elm.value
    $(contentId).append('<p class="m-0"><span class="fw-bold">'+ capitalize(elm.name) +'</span><span> : '+ elm.value +'</span></p>')
  });

  // ASSIGN JSON VALUE TO HIDDEN FIELD
  var valueJson = JSON.stringify(obj);
  fieldHidden.val(valueJson)
};

document.addEventListener('turbo:load', function() {
  initRemoveCompanyLogo();

  var radioClass = '.payment_gateway_radio_opt';

  $.each( $(radioClass), function(idx, elm) {
    var pg = $(elm).attr('data-option-name');

    $(elm).on('change', function() {
      $('#kt_modal_payment_opt_' + pg).modal({ backdrop: 'static', keyboard: false }); // DISABLED CLOSE ON OUTSIDE
      $('#kt_modal_payment_opt_' + pg).modal('show')
    });

    $("#kt_modal_payment_opt_"+ pg +"_submit").on('click', function(){
    	var formId      = "kt_modal_payment_opt_"+ pg +"_form";
    	var fieldId     = pg +"_options_field";
    	var modalId     = "#kt_modal_payment_opt_"+ pg;
    	var currentPgId = "#payment-gateway-" + pg;

      collectModalForm(formId, fieldId, pg);

      $(modalId).modal("hide");
      $(radioClass).attr('data-selected-opt', false);
      $(currentPgId).attr('data-selected-opt', true)
    })
  });

  $('.details_pg_flex').on('click', function() {
  	var formModalId = "#kt_modal_payment_opt_"+ $(this).attr('data-pg');
    $(formModalId).modal("show")
  })
})