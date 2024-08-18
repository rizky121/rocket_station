document.addEventListener('turbo:load', function() {
  check_selected_recipients();
})

function check_selected_recipients() {
  $('#select-recipients').change(function(e) {
    let current_recipients = $('.current-recipient');
    let selected = $(e.target).val();
  
    if (current_recipients.length <= 0 ) {
      return true
    }
  
    let current_selected = current_recipients.filter(function(i) {
      let user_id = $(this).data('user-id')
      return selected.includes((user_id).toString())
    })
  
    let destroy_selected = current_recipients.filter(function(i) {
      let user_id = $(this).data('user-id')
      return !selected.includes((user_id).toString())
    })
  
    current_selected.map(function(i, elm) {
      $(elm).val(false)
    })
  
    destroy_selected.map(function(i, elm) {
      $(elm).val(true)
    })
  })
}

// function requiredSelectBroadcast(checked_criteria){
//   var broadcastCriteria = checked_criteria.val();

//   $.each($('.broadcast-criteria-input'), function (i, elm) {
//     if ($(elm).attr('id') == broadcastCriteria) {
//       if (broadcastCriteria == 'birthday') {
//         $('.birthday-format-section').removeClass('d-none');
//         requiredBroadcastBirthday();
//       } else {
//         $(elm).find('select').prop('disabled', false);
//         $(elm).removeClass('d-none');
//       }
//     } else {
//       if ($(elm).attr('id') == 'birthday') {
//         $('.birthday-format-section').addClass('d-none');
//       }
//       $(elm).find('select').prop('disabled', true);
//       $(elm).find('input').prop('disabled', true);
//       $(elm).addClass('d-none');
//     }
//   })
// }

// function requiredBroadcastBirthday() {
//   if ($('#checkbox-birthday-format').is(':checked')) {
//     $('.broadcast-criteria-input.month-format#birthday').find('select').prop('disabled', false);
//     $('.broadcast-criteria-input.month-format#birthday').removeClass('d-none');
//     $('.broadcast-criteria-input.date-format#birthday').find('input').prop('disabled', true);
//     $('.broadcast-criteria-input.date-format#birthday').addClass('d-none');
//   } else {
//     $('.broadcast-criteria-input.date-format#birthday').find('input').prop('disabled', false);
//     $('.broadcast-criteria-input.date-format#birthday').removeClass('d-none');
//     $('.broadcast-criteria-input.month-format#birthday').find('select').prop('disabled', true);
//     $('.broadcast-criteria-input.month-format#birthday').addClass('d-none');
//   }
// }
