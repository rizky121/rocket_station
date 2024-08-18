document.addEventListener('turbo:load', function() {
  check_unlimited_checkbox();
  $('#is_unlimited-checkbox').click(function(){
    check_unlimited_checkbox();
  });

  check_percentage_checkbox();
  $('#is_percentage-checkbox').click(function(){
    check_percentage_checkbox();
  });

  update_available_limit();
  $('body').on('keyup', '#limit-field', function(e){
    update_available_limit();
  })

  $('body').on('change', '#limit-field', function(e){
    var value = parseInt($(this).val());
    var min   = parseInt($(this).attr('min'));
    if (value < min) { $(this).val(min) };
    update_available_limit();
  })
})

function check_percentage_checkbox(){
  if($('#is_percentage-checkbox').prop('checked') == true){
    $('#amount-field').addClass('d-none');
    $('#currency-field').addClass('d-none');
    $('#percentage-field').removeClass('d-none');
  }else{
    $('#amount-field').removeClass('d-none');
    $('#currency-field').removeClass('d-none');
    $('#percentage-field').addClass('d-none');
  }
}

function check_unlimited_checkbox(){
  if($('#is_unlimited-checkbox').prop('checked') == true){
    $('#limit-field').prop('disabled', true);
    $('.limit-field-section').hide();
    $('#available-field').val('Unlimited');
  }else{
    $('#limit-field').prop('disabled', false);
    $('.limit-field-section').show();
    update_available_limit();
  }
}

function update_available_limit(){
  var limitElm = $('#limit-field');
  var limit = parseInt(limitElm.val());
  var used = parseInt($('#used-field').val());

  if (limitElm.val() == "") {
    var min = parseInt(limitElm.attr('min'));
    limitElm.val(min);
    return
  }

  if (limit >= used) {
    $('#available-field').val(limit - used)
  }
}
