"use strict";

var KTCreateEvent = (function () {
  var e,
    t,
    i,
    o,
    s,
    r,
    formTag,
    a = [];
  return {
    init: function () {
      (e = document.querySelector("#kt_modal_create_account")) &&
        new bootstrap.Modal(e),
        (t = document.querySelector("#create-event-stepper")),
        (i = t.querySelector("#create-event-form")),
        (o = t.querySelector('[data-kt-stepper-action="submit"]')),
        (s = t.querySelector('[data-kt-stepper-action="next"]')),
        (formTag = $(i).parent("form")[0]),
        (r = new KTStepper(t)).on("kt.stepper.changed", function (e) {
          4 === r.getCurrentStepIndex()
            ? (o.classList.remove("d-none"),
              o.classList.add("d-inline-block"),
              s.classList.add("d-none"))
            : 5 === r.getCurrentStepIndex()
            ? (o.classList.add("d-none"), s.classList.add("d-none"))
            : (o.classList.remove("d-inline-block"),
              o.classList.remove("d-none"),
              s.classList.remove("d-none"));
        }),
        r.on("kt.stepper.next", function (e) {
          // console.log("stepper.next");
          var t = a[e.getCurrentStepIndex() - 1];
          t
            ? t.validate().then(function (t) {
                // console.log("validated!");
                if ("Valid" == t) {
                  setUpdatedEachStep(`#${formTag.id}`, e.getCurrentStepIndex());
                  $(".tooltip").hide();
                  e.goNext();
                  KTUtil.scrollTop();
                } else {
                  Swal.fire({
                    text: "Sorry, looks like there are some errors detected, please try again.",
                    icon: "error",
                    buttonsStyling: !1,
                    confirmButtonText: "Ok, got it!",
                    customClass: { confirmButton: "btn btn-light" },
                  }).then(function () {
                    KTUtil.scrollTop();
                  });
                }
              })
            : (e.goNext(), KTUtil.scrollTop());
        }),
        r.on("kt.stepper.previous", function (e) {
          $("#finish-setup").hide();
          // console.log("stepper.previous");
          e.goPrevious();
          KTUtil.scrollTop();
        }),
        a.push(
          FormValidation.formValidation(i, {
            fields: {
              'event[title_en]': {
                validators: {
                  notEmpty: { message: "Event english title is required" },
                },
              },
              'event[title_zh_ch]': {
                validators: {
                  notEmpty: { message: "Event chinese title is required" },
                },
              },
              'event[description_en]': {
                validators: {
                  notEmpty: { message: "Event english description is required" },
                },
              },
              'event[description_zh_ch]': {
                validators: {
                  notEmpty: { message: "Event chinese description is required" },
                },
              },
              'event[event_category_id]': {
                validators: {
                  notEmpty: { message: "Event category is required" },
                },
              },
              'event[audience_type]': {
                validators: {
                  notEmpty: { message: "Event audience type is required" },
                },
              },
              'event[country_id]': {
                validators: {
                  notEmpty: { message: "Event country is required" },
                },
              },
            },
            plugins: {
              trigger: new FormValidation.plugins.Trigger(),
              // bootstrap: new FormValidationBootstrap5({
              //   rowSelector: ".fv-row",
              //   eleInvalidClass: "",
              //   eleValidClass: "",
              // }),
            },
          })
        ),
        a.push(
          FormValidation.formValidation(i, {
            fields: {
              'event[venue_id]': {
                validators: {
                  notEmpty: { message: "Event venue is required" },
                },
              },
              'event[platform_id]': {
                validators: {
                  notEmpty: { message: "Event platform id is required" },
                },
              },
              'event[platform_url]': {
                validators: {
                  notEmpty: { message: "Event platform URL is required" },
                },
              }
            },
            plugins: {
              trigger: new FormValidation.plugins.Trigger(),
              // bootstrap: new FormValidationBootstrap5({
              //   rowSelector: ".fv-row",
              //   eleInvalidClass: "",
              //   eleValidClass: "",
              // }),
              excluded: new FormValidation.plugins.Excluded({
                excluded: function(field, e, eles) {
                  const selectedEventType   = $("input[name='event[is_online]']:checked").attr('id')
                  let conditionOnlineEvent  = (field == 'event[venue_id]' && selectedEventType === 'is-online-event')
                  let conditionOfflineEvent = (['event[platform_id]', 'event[platform_url]'].includes(field) && selectedEventType === 'is-offline-event')
                  return conditionOnlineEvent || conditionOfflineEvent
                }
              })
            },
          })
        ),
        a.push(
          FormValidation.formValidation(i, {
            fields: {
              'event[reminder1]': {
                validators: {
                  notEmpty: { message: "Event reminder 1 date is required" },
                },
              },
            },
            plugins: {
              trigger: new FormValidation.plugins.Trigger(),
              // bootstrap: new FormValidationBootstrap5({
              //   rowSelector: ".fv-row",
              //   eleInvalidClass: "",
              //   eleValidClass: "",
              // }),
            },
          })
        ),
        a.push(
          FormValidation.formValidation(i, {
            fields: {
              'event[ticket_sku]': {
                validators: {
                  notEmpty: { message: "Ticket SKU is required" },
                },
              },
              'event[sale_start_date]': {
                validators: {
                  notEmpty: { message: "Ticket sale start date is required" },
                },
              },
              'event[sale_end_date]': {
                validators: {
                  notEmpty: { message: "Ticket sale end date is required" },
                },
              },
            },
            plugins: {
              trigger: new FormValidation.plugins.Trigger(),
              // bootstrap: new FormValidationBootstrap5({
              //   rowSelector: ".fv-row",
              //   eleInvalidClass: "",
              //   eleValidClass: "",
              // }),
            },
          })
        ),
        o.addEventListener("click", function (e) {
          a[3].validate().then(function (t) {
            // console.log("validated!");
            if ("Valid" == t) {
              setUpdatedEachStep(`#${formTag.id}`, 4);

              e.preventDefault();
              (o.disabled = !0);
              o.setAttribute("data-kt-indicator", "on");

              setTimeout(function () {
                $(".tooltip").hide();
                o.removeAttribute("data-kt-indicator"),
                  (o.disabled = !1),
                  r.goNext();
                  $("#finish-setup").show();
              }, 2e3);
            } else {
              Swal.fire({
                text: "Sorry, looks like there are some errors detected, please try again.",
                icon: "error",
                buttonsStyling: !1,
                confirmButtonText: "Ok, got it!",
                customClass: { confirmButton: "btn btn-light" },
              }).then(function () {
                KTUtil.scrollTop();
              });
            }
          });
        }),
        $(i.querySelector('[name="card_expiry_month"]')).on(
          "change",
          function () {
            a[3].revalidateField("card_expiry_month");
          }
        ),
        $(i.querySelector('[name="card_expiry_year"]')).on(
          "change",
          function () {
            a[3].revalidateField("card_expiry_year");
          }
        ),
        $(i.querySelector('[name="business_type"]')).on("change", function () {
          a[2].revalidateField("business_type");
        });
    },
  };
})();

function setUpdatedEachStep(formElem, currentIndex) {
  var form     = $(formElem);
  var formData = form.serializeArray();
  var formPath = form.attr("action") + "?format=json&step=" + currentIndex;
  var respond  = false;

  updateSetup(formPath, formData, function(result) {
    if (result.errors != undefined) {
      respond = false;
    } else {
      // console.log("result", result)
      respond = true;
    }
  },
  function(xhr, textStatus, errorThrown) {
    var _respond      = false;
    var response     = JSON.parse(xhr.responseText);
    var responseKeys = Object.keys(response)
    var errorMessages = "";

    for (i = 0; i < responseKeys.length; i++) {
      let key        = responseKeys[i];
      let nextKey    = responseKeys[i + 1];
      let attribute  = key.replace(".", " ");
          attribute  = attribute.replace("_", " ");
      errorMessages += response[key];

      if (nextKey != undefined) {
        errorMessages += ", ";
      }
    };

    Swal.fire(
      "Error", errorMessages, 'error'
    )
  });

  return respond
}

function updateSetup(url, data, callback, callbackError) {
  return $.ajax({
      url: url,
      type: 'put',
      data: data,
      dataType: 'JSON',
      success: callback,
      error: callbackError,
      async: false
  });
}

function initRepeater(elmId, defaultValues) {
  $(`#${elmId}`).repeater({
    initEmpty: false,
    defaultValues: defaultValues,
    show: function (e) {
      $(this).slideDown();

      setTimeout(function() {
        var deleteButtons = $("div").find(`[data-repeater-delete='${elmId}']`);
        for (var i = 0; i < deleteButtons.length; i++) {
          $(deleteButtons[i]).data('idx', i);
        }

        var latestDeleteButton = deleteButtons[deleteButtons.length - 1];
        var repeaterIndex = $(`div[data-repeater-item="${elmId}"]`).length;
        // Periods
        var repeaterItem     = $(latestDeleteButton).parent().parent();
        var repeaterIndexElm = repeaterItem.children().find('.repeater-index')[0];

        if (repeaterIndexElm == undefined) {
          // Pricing tier
          repeaterItem     = repeaterItem.parent().parent().parent();
          repeaterIndexElm = repeaterItem.children().find('.repeater-index')[0];
        }

        repeaterItem.data('param-id', '');
        repeaterIndexElm.innerHTML = repeaterIndex;

        var itemIdInput = repeaterItem.children().find(".item-id")[0];
        if (itemIdInput != undefined) {
          itemIdInput.remove();
        };

        var selectInputs = repeaterItem.children().find('.form-select');
        if (selectInputs != undefined) {
          $.each(selectInputs, function(i, input) {
            var currentSelectId = $(input).attr('id');
            $(input).attr('id', `${currentSelectId}-${repeaterIndex}`);
  
            $(input).select2({
              theme: "bootstrap5",
              width: "100%"
            });
          });
        }

        repeaterItem.children().find('.select2-selection').addClass('form-select form-select-solid fw-bolder');

        initDatePicker();
      }, 2000);
    },
    hide: function (e) {
      var deleteButton = $(this).find(`[data-repeater-delete='${elmId}']`);
      var paramName = $(this).data('param-name');
      var paramId = $(this).data('param-id');
      var idx = deleteButton.data('idx');

      var deleteInputs = `
        <input type="hidden" name="${paramName}[${idx}][id]" value="${paramId}">
        <input type="hidden" name="${paramName}[${idx}][_destroy]" value="1">
      `;

      $(`#deleted-${elmId}`).append(deleteInputs);

      $(this).slideUp(e);
    },
  });
}

function initDatePicker() {
  flatpickr('.date-picker', {
    dateFormat: "d/m/Y",
  });

  flatpickr('.datetime-picker', {
    enableTime: true,
    dateFormat: "d/m/Y H:i",
  });
}

function initEventTypeAttributes() {
  $(".btn-check-event-type").click(function(){
    if ($("#is-online-event").is(":checked")) {
      $('#offline-event-attributes').hide();
      $('#online-event-attributes').show();
    } else if ($("#is-offline-event").is(":checked")) {
      $('#online-event-attributes').hide();
      $('#offline-event-attributes').show();
    }
  });
}

document.addEventListener('turbo:load', function() {
  if (($("#create-event-stepper").length > 0) && ($("#create-event-form").length > 0)) {
    KTCreateEvent.init();

    initDatePicker();
    initEventTypeAttributes();
  }

  var defaultRepeaterValues = {
    "text-input-name": "value"
  };

  if ($('#event-periods').length > 0) {
    initRepeater('event-periods', defaultRepeaterValues);
  }

  if ($('#event-pricing-tiers').length > 0) {
    initRepeater('event-pricing-tiers', defaultRepeaterValues);
  }

  if ($('#attendee-info-options').length > 0) {
    initRepeater('attendee-info-options', defaultRepeaterValues);
  }
})
