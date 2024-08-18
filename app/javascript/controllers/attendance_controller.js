import { Controller } from "@hotwired/stimulus"
import { swalConfirmSuccess, swalConfirmFailed } from "../@libs/custom/global";

export default class extends Controller {
  static values = {
    url: String,
    token: String
  }
  static targets = [ "ticketUid", "eventTitle", "eventDate", "ticketCode", "attendTime", "latitude", "longitude", "submitBtn" ]

  submitAttendance(elm) {
    elm.preventDefault();

    let datas = { 'attendance': {} }
    datas['attendance']['ticket_uid']  = $(this.ticketUidTarget).val();
    datas['attendance']['ticket_code'] = $(this.ticketCodeTarget).val();
    datas['attendance']['event_title'] = $(this.eventTitleTarget).val();
    datas['attendance']['attend_time'] = $(this.attendTimeTarget).val();
    datas['attendance']['event_date']  = $(this.eventDataTarget).val();
    datas['attendance']['latitude']    = $(this.latitudeTarget).val();
    datas['attendance']['longitude']   = $(this.longitudeTarget).val();

    $.ajax({
      url: this.urlValue,
      method: 'post',
      contenType: 'application/json',
      headers: {
        'access_token': this.tokenValue
      },
      data: datas,
      dataType: 'json',
      success: function(res) {
        success_message = {
          successTitle: "Attendance Successfully Created",
          successMessage: ''
        }
        swalConfirmSuccess(success_message, '/');
      },
      error: (err, status) => {
        let error = { errorTitle: err.responseJSON.error_title }
        swalConfirmFailed(error, err.responseJSON.error_message);
        $(this.submitBtnTarget).attr('disabled', false);
      }
    });
  }
}
