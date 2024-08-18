document.addEventListener('turbo:load', function() {
  checkSelectedTicketType();
})

function checkSelectedTicketType() {
  $(".ticket-type-participant").on("change", function () {
    var value = $(this).val();
    var IDs = $(".quantity-container .order-item-container").map(function(){ return this.dataset.id; }).get();
    
    if (IDs.length > 0) {
      removeUnselectedTicketType(IDs, value);
    }

    $.each(value, function (idx, val) {
      // add order items form if order-item-container doesn't exist
      if ($(`.order-item-container[data-id=${val}]`).length == 0 ) {
        var title = $(`.ticket-type-participant option:selected[value=${val}]`).text();
        addQuantityInput(title, val);
      }
    });
  });
}

function addQuantityInput(title, id) {
  var QuantityInput = $(".qty-form-sample").clone();

  // Add ticket type title, fill ticket type id
  QuantityInput.find("#ticket-type-title").html(title);
  QuantityInput.find('#quantity-input').prop('required', true);
  QuantityInput.find('#ticket-type-id-input').val(id);

  QuantityInput.attr('data-id', id);
  QuantityInput.addClass('order-item-container');
  QuantityInput.removeClass(["qty-form-sample", "d-none"]);
  $(".quantity-container").append(QuantityInput);
}

function removeUnselectedTicketType(ids, values) {
  var unselected = ids.filter(function(obj) { return values.indexOf(obj) == -1; });

  $.each(unselected, function (idx, val) {
    $(`.order-item-container[data-id=${val}]`).remove();
  })
}
