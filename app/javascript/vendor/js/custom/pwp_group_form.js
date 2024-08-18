document.addEventListener("turbo:load", function() {
  batchSettings();
  handleVariantType()
})

function handleVariantType() {
  var productHaveVariant = $("#pwp_group_is_unlimited");
  $(productHaveVariant).change(function() {
    if ($(this).is(":checked")) {
      $(".pwp_group_limit_div #pwp_group_limit").val(0);
      $(".pwp_group_limit_div").addClass("d-none");
    } else {
      $(".pwp_group_limit_div").removeClass("d-none");
    }
  })
};

function batchSettings() {
  $("body").on("click", ".apply-batch-setting", function(){
    var discount = $(".input-batch-discount").val();
    var qty      = $(".input-batch-qty").val();

    var discountAmount, discountPrice, oriPrice;
    $.each($(".pwp-item-price"), function(_idx, elm){
      if (discount == '') {
        return true
      } else {
        discount = parseFloat(discount)
      }
      oriPrice       = parseFloat(elm.dataset.originalPrice);
      discountAmount = (discount/100)*oriPrice;
      discountPrice  = oriPrice - discountAmount;
      elm.value = discountPrice.toFixed(2)
    });

    $.each($(".pwp-item-qty"), function(_idx, elm){
      if (qty == '') {
        return true
      } else {
        qty = parseInt(qty)
      }
      elm.value = qty
    })
  })
}