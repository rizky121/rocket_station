import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    url: String,
    token: String
  }

  static targets = [ "userCount", "filterInput", "broadcastRadio", "inputContainer", "BirthdayMonthFormat" ]

  connect() {
    $.each($(this.filterInputTargets), function(_idx, elm) {
      $(elm).on('select2:select select2:unselect', function() {
        let event = new Event('change', { bubbles: true })
        this.dispatchEvent(event);
      })
    })
  }

  requiredSelectBroadcast() {
    let checkedValues = this.checkedValues

    $.each(this.inputContainerTargets, (_idx, elm) => {
      if (checkedValues.includes($(elm).attr('id'))) {
        if ($(elm).attr('id') == 'birthday') {
          $('.birthday-format-section').removeClass('d-none');
          this.requiredBroadcastBirthday()
        } else {
          $(elm).find('select').prop('disabled', false);
          $(elm).removeClass('d-none');
        }
      } else {
        if ($(elm).attr('id') == 'birthday') {
          $('.birthday-format-section').addClass('d-none');
        }
        $(elm).find('select').prop('disabled', true);
        $(elm).find('input').prop('disabled', true);
        $(elm).addClass('d-none');
      }
    })

    this.getTotalReceivers()
  }

  requiredBroadcastBirthday() {
    let monthFilterContainer = this.birthdayFilterInputs.filter((elm) => $(elm).hasClass('month-format'));
    let dateFilterContainer = this.birthdayFilterInputs.filter((elm) => $(elm).hasClass('date-format'));

    if ($(this.BirthdayMonthFormatTarget).is(':checked')) {
      $(monthFilterContainer).find('select').prop('disabled', false);
      $(monthFilterContainer).removeClass('d-none');
      $(dateFilterContainer).find('input').prop('disabled', true);
      $(dateFilterContainer).addClass('d-none');
    } else {
      $(dateFilterContainer).find('input').prop('disabled', false);
      $(dateFilterContainer).removeClass('d-none');
      $(monthFilterContainer).find('select').prop('disabled', true);
      $(monthFilterContainer).addClass('d-none');
    }
  }

  getTotalReceivers() {
    $.ajax(
      {
        url: this.urlValue,
        method: 'post',
        dataType: 'json',
        headers: {
          'access_token': this.tokenValue
        },
        data: this.selectedData,
        success: (res) => {
          $(this.userCountTarget).html(res.total_receivers.toLocaleString());
        }
      }
    )
  }

  get enableFileInputs() {
    return this.filterInputTargets.filter((elm) => !$(elm).is(':disabled'))
  }

  get selectedData() {
    let datas = { 'criteria_filters': {} }
    $.each(this.enableFileInputs, function (_idx, elm) {
      if ($(elm).val()) {
        datas['criteria_filters'][$(elm).data('filter-name')] = $(elm).val()
      }
    })

    return datas
  }

  get checkedValues() {
    return this.broadcastRadioTargets.filter((elm) => { return $(elm).is(':checked') })
                                     .map((elm) => $(elm).val())
  }

  get birthdayFilterInputs() {
    return this.inputContainerTargets.filter((elm) => $(elm).attr('id') == 'birthday')
  }
}
