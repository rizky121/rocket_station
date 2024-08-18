document.addEventListener('turbo:load', function() {
  var event_count = $('#event_count').val(),
      product_count = $('#product_count').val(),
      item_count = parseInt(event_count) + parseInt(product_count);
  if (item_count == 1 && $(".out-off-stock-alert").length < 1) {
    $('.cart-check-item').addClass('d-flex').removeClass('d-none');
    $('body .cart-checkbox').click();
    countTotal();
    showAvailablePwpItem()
  }

  $('body').on('click', '.cart-checkbox', function(e){
    if ($(this).is(':checked')) {
      $('.cart-check-' + $(this).data('cart-id')).addClass('d-flex').removeClass('d-none');
    } else {
      $('.cart-check-' + $(this).data('cart-id')).addClass('d-none').removeClass('d-flex');
      var children = $("[data-parent-id='"+ $(this).data('cart-id') +"']:not([disabled='disabled'])");
      var cartItemParent;
      $.each(children, function(_idx, elm) {
        $(elm).prop('checked', false);
        cartItemParent = $(elm).parents(".cart-item-pwp").find(".cart-item-parent-" + $(elm).attr("data-cart-id"));
        cartItemParent.val('');
        $(".cart-item-pwp.cart-"+ $(elm).data('cart-id')).addClass("d-none");
        $('.cart-check-' + $(elm).data('cart-id')).addClass('d-none').removeClass('d-flex')
      })
      $("#choose-pwp-button-" + $(this).data('cart-id')).addClass("d-none");
    }

    $('#total_cost_without_discount').removeClass('d-none');
    $('#total_cost_with_discount').addClass('d-none');
    $('#promo_code_field').val('')
    $('#promotion_code_field').val('')
    $('#promotion_amount_field').val('0')
    showAvailablePwpItem($(this).data('cart-id'));
    countTotal()
  });

  $('body').on('click', '.cart-pwp-checkbox', function(){
    var parentId = $(this).attr("data-parent-id");
    var minTransaction = parseFloat($("#choose-pwp-button-" + parentId + " .kt_pwp_item_toggle").data('min-transaction'));
    if ($(".checkbox-input-"+ parentId + " input").is(':checked') && countSubtotal() >= minTransaction) {
      if ($(this).is(':checked')) {
        $('.cart-check-' + $(this).data('cart-id')).addClass('d-flex').removeClass('d-none');
      } else {
        $('.cart-check-' + $(this).data('cart-id')).addClass('d-none').removeClass('d-flex');
      };
      $('#total_cost_without_discount').removeClass('d-none');
      $('#total_cost_with_discount').addClass('d-none');
      $('.promotion-field').val('');
      $('#promotion_amount_field').val('0');
      countTotal()
    } else { return false }
  })

  $('body').on('click', '.delete-cart-item', function(e){
    var delete_cart_item_url = $(this).data('url');
    var footer_massage = $(this).data('footer');
    Swal.fire({
      title: "Are you sure?",
      text: "You won't be able to revert this!",
      icon: "warning",
      footer: footer_massage,
      buttonsStyling: false,
      showCancelButton: true,
      confirmButtonText: 'Yes, Delete!',
      cancelButtonText: 'Cancel',
      customClass: {
          cancelButton: 'btn btn-active-light-primary',
          confirmButton: 'btn btn-danger'
      }
    }).then((result) => {
      if (result.isConfirmed) {
        $.ajax({
          beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
          type: "DELETE",
          url: delete_cart_item_url,
        })
      }
    });
  })

  $('body').on('focusout', '.input-qty-items', function(e){
    var defaultValue = parseInt(e.currentTarget.defaultValue);
    var value = parseInt(e.currentTarget.value);
    if (defaultValue == value){
        return
    };

    var max = $(this).data('max');
    if (value > max) {
      e.currentTarget.value = max;
      value = max
    }

    if (value < 1) {
      e.currentTarget.value = 1;
      value = 1
    }
    var update_qty_url = $(this).data('url');
    var ticket_type_id = $(this).data('ticket-type-id');
    $.ajax({
      beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
      type: "POST",
      url: update_qty_url,
      data: {
        qty: e.currentTarget.value,
        ticket_type_id: ticket_type_id
      },
    })
  });

  $('body').on('click', '.deduct-cart-item', function(e){
    var ticket_type_id = $(this).data('ticket-type-id');
    var deduct_url = $(this).data('url');
    var current_qty = parseInt($('.qty-' + ticket_type_id).val());
    var max = $(this).data('max');

    if (current_qty > 1) {
      if (current_qty > max) {
        $('.qty-' + ticket_type_id).val(max)
        var qty = max;
      }else{
        $('.qty-' + ticket_type_id).val(current_qty - 1)
        var qty = current_qty - 1
      }

      $.ajax({
        beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
        type: "POST",
        url: deduct_url,
        data: {
          qty: qty
        }
      })
    }
  });

  $('body').on('focusout', '.input-qty-product-items', function(e){
    var defaultValue = parseInt(e.currentTarget.defaultValue);
    var value = parseInt(e.currentTarget.value);
    if (defaultValue == value){
        return
    };

    var max = $(this).data('max');
    if (value > max) {
      e.currentTarget.value = max;
      value = max
    };

    if (value < 1) {
      e.currentTarget.value = 1;
      value = 1
    };

    var update_qty_url = $(this).data('url');
    var variant_id = $(this).data('variant-id');
    $.ajax({
      beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
      type: "POST",
      url: update_qty_url,
      data: {
        qty: e.currentTarget.value,
        variant_id: variant_id
      },
    })
  });

  $('body').on('click', '.deduct-cart-product-item', function(e){
    var variant_id = $(this).data('variant-id');
    var deduct_url = $(this).data('url');
    var current_qty = parseInt($('.qty-' + variant_id).val());
    var max = $(this).data('max');

    if (current_qty > 1) {
      if (current_qty > max) {
        $('.qty-' + variant_id).val(max)
        var qty = max;
      }else{
        $('.qty-' + variant_id).val(current_qty - 1)
        var qty = current_qty - 1
      }

      $.ajax({
        beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
        type: "POST",
        url: deduct_url,
        data: {
          qty: qty
        }
      })
    }
  });

  $('#cart-form').on('submit', function(){
    var checked_item = $(".cart-checkbox:checked").length;
    if(!checked_item) {
      Swal.fire({
        text: "Please choose minimum 1 item.",
        icon: "warning",
        buttonsStyling: false,
        confirmButtonText: "Close",
        customClass: {
          confirmButton: "btn btn-primary"
        }
      })
      return false;
    } else {
      // NEXT : MAKE THIS GLOBAL FOR ALL SUBMIT BUTTON
      var submitButton = document.getElementById('kt_ecommerce_edit_order_submit');
      submitButton.setAttribute('data-kt-indicator', 'on');
      submitButton.disabled = true;
      // NEXT : MAKE THIS GLOBAL FOR ALL SUBMIT BUTTON
    }
  });

  function countTotal(){
    var subtotal = countSubtotal() + countSubtotalPwp();

    $('#total_without_discount').text('RM' + parseFloat(subtotal).toFixed(2).replace(/(\d)(?=(\d\d\d)+(?!\d))/g, "$1,"))
    $("#btn-check-promo").data("subtotal", subtotal)
  };

  function countSubtotal() {
    var subtotal = 0;
    $.each($('.subtotal-item'), function() {
      if($(this).parents('.check-item').is(":visible")){
        subtotal += parseFloat($(this).data('subtotal'))
      }
    });

    return subtotal
  }

  function countSubtotalPwp() {
    var subtotal = 0;
    $.each($('.subtotal-pwp-item'), function() {
      if($(this).parents('.check-item').is(":visible")){
        subtotal += parseFloat($(this).data('subtotal'))
      }
    });

    return subtotal
  }

  function showAvailablePwpItem(parentId = "") {
    if ($(".cart-item-pwp:not('.d-none') .cart-pwp-checkbox").length > 0) {
      parentId = $(".cart-item-pwp:not('.d-none') .cart-pwp-checkbox").attr("data-parent-id")
    } else if ($('input[data-parent-cart="true"]:checked').length > 0) {
      parentId = $('input[data-parent-cart="true"]:checked')[0].dataset.cartId
    };
    if ($("#choose-pwp-button-" + parentId + " .kt_pwp_item_toggle").length < 1) { return };
    if (!$('input[data-parent-cart="true"]').is(':checked')) {
      $(".min-transaction-low").addClass("d-none");
      return
    };

    if (parentId == "") {
      var children = $("#kt_ecommerce_edit_order_product_table .cart-pwp-checkbox:not([disabled='disabled']");
    } else {
      var children = $("[data-parent-id='"+ parentId +"']:not([disabled='disabled'])");
    }

    // SHOW CART_ITEM_PWP
    $.each(children, function(_idx, elm) {
      $(elm).parents(".cart-item-pwp.d-none").removeClass("d-none");
    })

    // SHOW BUTTON CHOOSE PWP ITEM
    $("#choose-pwp-button-" + parentId +".d-none").removeClass("d-none");

    var ktPwpItemToggle = $("#choose-pwp-button-" + parentId + " .kt_pwp_item_toggle");
    var minTransaction = parseFloat(ktPwpItemToggle.data('min-transaction'));
    if (countSubtotal() >= minTransaction) {
      var cartItemParent;
      $.each(children, function(_idx, elm) {
        $(elm).prop('checked', true);
        cartItemParent = $(elm).parents(".cart-item-pwp").find(".cart-item-parent-" + $(elm).attr("data-cart-id"));
        cartItemParent.val(cartItemParent.attr("data-value"));
        $('.cart-check-' + $(elm).data('cart-id')).addClass('d-flex').removeClass('d-none')
      })

      ktPwpItemToggle.removeAttr("disabled");
      if ($(".min-transaction-low.d-none").length < 1) {
        ktPwpItemToggle.click()
        $("#kt_pwp_item").attr('data-drawer-shown', true)
      } else if ($(".cart-item-pwp").length < 1) {
        ktPwpItemToggle.click()
        $("#kt_pwp_item").attr('data-drawer-shown', true)
      } else if ($("#kt_pwp_item").attr('data-drawer-shown') != "true") {
        ktPwpItemToggle.click()
        $("#kt_pwp_item").attr('data-drawer-shown', true)
      };
      $(".min-transaction-low").addClass("d-none")
    } else {
      $(".min-transaction-low").removeClass("d-none")
      $(".min-transaction-low em").text("Please add more "+ $(".min-transaction-low").attr("data-currency") +""+ (minTransaction - countSubtotal()) + " for add PWP Item.")
      ktPwpItemToggle.attr("disabled", "disabled");
      $("#kt_ecommerce_edit_order_product_table .cart-pwp-checkbox").prop('checked', false)
    }
  }

  $("#btn-check-promo").on('click', function(){
    var promo_code = $('#promo_code').val();
    var check_promo_url = $(this).data('url');
    var subtotal = $(this).data('subtotal'),
        cartItemIds = [];
    $.each($(".cart-checkbox:checked"), function (idx, elm) {
      cartItemIds.push(elm.value)
    })

    if (parseFloat(subtotal) < 1) {
      Swal.fire({
        text: "Please choose one or more item first!",
        icon: "error",
        buttonsStyling: false,
        confirmButtonText: "Close",
        customClass: {
            confirmButton: "btn btn-primary"
        }
      })

      return
    }

    $.ajax({
      url: check_promo_url,
      data: {
        promo_code: promo_code,
        subtotal: subtotal,
        cart_item_ids: cartItemIds
      },
    })
  })

  // HANDLER PWP_GROUP LIMIT
  if ($('.kt_pwp_item_toggle').length > 0) {
    if ($('#kt_pwp_item .pwp-list-available:checked').length >= parseInt($("#kt_pwp_item").data('max-pwp-items'))) {
      $('#kt_pwp_item .pwp-list-available:not(:checked)').attr("disabled", true)
    }
    $('body').on('change', '.pwp-list-available', function() {
      if ($("#kt_pwp_item").data('max-pwp-items') != 'unlimited') {
        if ($('#kt_pwp_item .pwp-list-available:checked').length >= parseInt($("#kt_pwp_item").data('max-pwp-items'))) {
          $('#kt_pwp_item .pwp-list-available:not(:checked)').attr("disabled", true)
        } else {
          $('#kt_pwp_item .pwp-list-available').removeAttr("disabled")
        }
      }
    })
  }
});
