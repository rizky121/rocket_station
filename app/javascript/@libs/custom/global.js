export function enfoceFocus() {
  $.fn.modal.Constructor.prototype.enforceFocus = function() {};
}

export function swalConfirmSubmit(elm, elmData, link) {
  var post_record = elmData.sendMethod == "post";
  var put_record  = elmData.sendMethod == "put";
  var delete_record = (elmData.sendMethod == "delete") || (elm.hasClass("delete-data-record"));

  var authenticity_token = $('meta[name="csrf-token"]').attr('content');
  var compiledToken, compiledLink;

  if (link.includes('?')) {
    compiledToken = `&authenticity_token=${authenticity_token}`;
  } else {
    compiledToken = `?authenticity_token=${authenticity_token}`;
  }

  compiledLink = `${link}${compiledToken}`;

  if (post_record || put_record || delete_record) {
    // swalConfirmSuccess(elmData);
    // change to ajax for method post, put and delete
    $.ajax({
      type: elmData.sendMethod,
      dataType: "json",
      url: compiledLink,
      success: function(response){
        swalConfirmSuccess(elmData, response.redirect_path);
      },
      error: function(error){
        var message = error.responseJSON.error
        swalConfirmFailed(elmData, message)
      }
    });
  } else {
    swalConfirmSuccess(elmData);
    window.location.href = link;
  }
}

export function swalConfirmShow(elm, elmData, link) {
  Swal.fire({
    title: elmData.warningTitle || "Are you sure ?",
    text: elmData.warningMessage,
    icon: "warning",
    showCancelButton: true,
    buttonsStyling: false,
    confirmButtonText: elmData.confirmButtonText || "Confirm",
    cancelButtonText: elmData.cancelButtonText || "Cancel",
    customClass: {
      confirmButton: "btn fw-bold btn-danger",
      cancelButton: "btn fw-bold btn-active-light-primary"
    }
  }).then(function(result) {
    if (result.value) {
      swalConfirmSubmit(elm, elmData, link);
    }
  });
}

export function swalConfirmSuccess(elmData, redirect_path) {
  if (elmData.noSuccessAlert != true) {
    // prevent undefined alert prompt
    setTimeout(function(){
      Swal.fire({
        title: elmData.successTitle,
        text: elmData.successMessage,
        icon: 'success'
      }).then(function(result) {
        if ((result.isConfirmed || result.isDismissed) && redirect_path != undefined) {
          window.location.href = redirect_path;
        }
      });
    }, 200);
  }
}

export function swalConfirmFailed(elmData, message) {
  if (elmData.noSuccessAlert != true) {
    // prevent undefined alert prompt
    setTimeout(function(){
      Swal.fire(
        elmData.errorTitle, message, "error"
      )
    }, 200);
  }
}

export function swalConfirm(event) {
  let elm     = $(event.target);
  let elmData = elm[0].dataset;
  let link    = elm.attr("href");

  if (elmData.noConfirm == true) {
    swalConfirmSubmit(elm, elmData, link);
  } else if (elm.data("warning-title") != undefined) {
    swalConfirmShow(elm, elmData, link);
  }
}

export function initConfirmDelete() {
  $(".sa-confirm").on('click', function (event) {
    event.preventDefault();
    swalConfirm(event);
    enfoceFocus();
  });
}

export function initSelect2Inputs() {
  var inputs = $(".form-select");

  if (inputs.length != 0 ) {
    $.each(inputs, function(i, input) {
      var _tagName = $(input).prop("tagName");
      if (($(input).attr("data-init") == undefined)) {
        var tag_id     = $(input).attr("id");
        $(`#${tag_id}`).select2({
          theme: "bootstrap5",
          width: "100%"
        });
        $(`#${tag_id}`).attr("data-init", true);
      }
    });

    $('.select2-selection').addClass('form-select fw-bolder');
  }
}

export function initDatePicker() {
  flatpickr('.date-picker', {
    dateFormat: "d/m/Y",
  });

  flatpickr('.datetime-picker', {
    enableTime: true,
    dateFormat: "d/m/Y H:i",
  });

  flatpickr('.birth-date-picker', {
    dateFormat: "d/m/Y",
    maxDate: "today"
  });

  flatpickr('.daterange-picker', {
    mode: 'range',
    dateFormat: "d/m/Y",
    onChange: function(selectedDates, dateStr, instance) {
      // set value format using '-' as separator daterange (flatpickr using 'to' as separator daterange)
      if (selectedDates.length == 2) {
        var value
        if (dateStr.includes('to')) {
          value = dateStr.replace('to', '-')
        } else {
          value = `${dateStr} - ${dateStr}`
        }
        $($(this)[0].input).val(value)
      }
    },
    onReady: function(selectedDates, dateStr, instance) {
      var defaultValue = $(instance.input).attr('value');
      if (defaultValue != undefined) {
        instance.setDate(defaultValue.split(' - '));
        $(instance.input).val(defaultValue);
      }
    }
  });
}

export function initAdvancedFilterToggle() {
  let advancedFilters = $('.advanced-filter');

  if (advancedFilters.length != 0 ) {
    $.each(advancedFilters, function(i, advancedFilter) {
      if ($(advancedFilter).data('init') == undefined) {
        $(advancedFilter).on('click', function(e) {
          e.preventDefault();
          var target = $(this).data('target');
          $(target).slideToggle(500);
        });
        $(advancedFilter).data('init', true);
      }
    });
  }
}

export function sidebarToggle() {
  let sideToggle = $('#kt_aside_toggle');

  if (sideToggle.length != 0 && sideToggle.data('init') == undefined) {
    sideToggle.on('click', function() {
      let link = $(this).data('href');

      $('.large-logo').toggleClass('d-none');
      $('.small-logo').toggleClass('d-none');

      if (link.length > 0) {
        var authenticity_token = $('meta[name="csrf-token"]').attr('content');
        var compiledToken, compiledLink;

        if (link.includes('?')) {
          compiledToken = `&authenticity_token=${authenticity_token}`;
        } else {
          compiledToken = `?authenticity_token=${authenticity_token}`;
        }

        compiledLink = `${link}${compiledToken}`

        $.ajax({
          url: compiledLink,
          dataType: 'script',
          method: 'put'
        });
      }
    });

    sideToggle.data('init', true);
  }
}

export function removeButtonLoading(elemId) {
  var button = $(`#${elemId}`);
  button.data('data-kt-indicator', 'off');
  button.disabled = false;
}

export function bulkAttendanceButton() {
  $('#bulk-attendance-button').on('click', function() {
    var ticketUids        = '';
    var attendanceInputs = $('.form-attendance-input').filter(':checked');
    for (var i = 0; i < attendanceInputs.length; i++) {
      var attendanceInput = $(attendanceInputs[i]);
      ticketUids += `${attendanceInput.val()},`;
    }
    $('#ticket-uids').val(ticketUids.slice(0, -1));
  });
}

export function initUserDashboardSliders() {
  var slidersElements = ['event-slider', 'banner-slider'];

  $.each(slidersElements, function(_i, sliderId) {
    var elmSlider = $(`#${sliderId}`);

    if (elmSlider.length != 0) {
      elmSlider.carousel();
    }
  });
}

window.enfoceFocus = enfoceFocus;
window.initConfirmDelete = initConfirmDelete;
window.initSelect2Inputs = initSelect2Inputs;
window.initDatePicker = initDatePicker;
window.initAdvancedFilterToggle = initAdvancedFilterToggle;
window.sidebarToggle = sidebarToggle;
window.bulkAttendanceButton = bulkAttendanceButton;
window.refreshFsLightbox = refreshFsLightbox;
window.initUserDashboardSliders = initUserDashboardSliders;

document.addEventListener('turbo:load', function() {
  initConfirmDelete();
  initSelect2Inputs();
  initDatePicker();
  initAdvancedFilterToggle();
  sidebarToggle();
  bulkAttendanceButton();
  refreshFsLightbox();
  initUserDashboardSliders();
});