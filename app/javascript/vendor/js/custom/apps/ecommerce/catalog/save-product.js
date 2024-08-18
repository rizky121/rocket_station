"use strict";
import Tagify from "@yaireo/tagify"

// Class definition
var KTAppEcommerceSaveProduct = function () {

  // Private functions
  // Init form repeater --- more info: https://github.com/DubFriend/jquery.repeater
  // Init condition select2
  // Init noUIslider
  // Init DropzoneJS --- more info:
  // Handle discount options
  const handleDiscount = () => {
    const discountOptions = document.querySelectorAll('input[name="discount_option"]');
    const percentageEl = document.getElementById('kt_ecommerce_add_product_discount_percentage');
    const fixedEl = document.getElementById('kt_ecommerce_add_product_discount_fixed');

    discountOptions.forEach(option => {
      option.addEventListener('change', e => {
        const value = e.target.value;

        switch (value) {
          case '2': {
            percentageEl.classList.remove('d-none');
            fixedEl.classList.add('d-none');
            break;
          }
          case '3': {
            percentageEl.classList.add('d-none');
            fixedEl.classList.remove('d-none');
            break;
          }
          default: {
            percentageEl.classList.add('d-none');
            fixedEl.classList.add('d-none');
            break;
          }
        }
      });
    });
  }

  // Shipping option handler
  const handleShipping = () => {
    const shippingOption = document.getElementById('kt_ecommerce_add_product_shipping_checkbox');
    const shippingForm = document.getElementById('kt_ecommerce_add_product_shipping');

    shippingOption.addEventListener('change', e => {
      const value = e.target.checked;

      if (value) {
        shippingForm.classList.remove('d-none');
      } else {
        shippingForm.classList.add('d-none');
      }
    });
  }

  // Category status handler
  // Condition type handler
  // Submit form handler

  // VARIANTS JS
  const MAX_OPTION_TYPE           = 3,
        REMOVE_NESTED_CL          = ".remove_nested_fields",
        HAVE_VARIANT_CHECKBOX_CL  = "#product-have-variant-input input[type='checkbox']",
        BUILD_VARIANT_BUTTON_CL   = "button#build-variant",
        VARIANT_DIV_CL            = "#kt_ecommerce_variant_list .fields:not([style*='display: none']) .variants_form",
        VARIANT_NAME_INPUT_CL     = VARIANT_DIV_CL + " .variant_name",
        OPTION_TYPE_IDS_CL        = ".option_type_ids",
        INV_WO_VARIANT_ID         = "#inventory-without-variant",
        INV_WO_VARIANT_INPUT_ID   = INV_WO_VARIANT_ID + " input[data-required='true']",
        INV_WITH_VARIANT_ID       = "#inventory-with-variant",
        VARIANT_ITEM_LIST_ID      = "#variant_item_list_table",
        INV_WITH_VARIANT_INPUT_ID = INV_WITH_VARIANT_ID + " input[data-required='true'], " + VARIANT_ITEM_LIST_ID + " input[data-required='true']";

  // TAGIFY
  // The DOM elements you wish to replace with Tagify
  function initiateTagify() {
    $.each($("input.tagify_input"), function(idx, elm) {
      if ($(elm).siblings('tags.tagify').length < 1) {
        initTagify(elm)
      }
    });
  }

  // Initialize Tagify components on the above inputs
  function initTagify(input, options = {}) {
    if (options.whitelist == undefined) {
      var whitelist = JSON.parse(input.dataset.myWhitelist)
    } else {
      var whitelist = options.whitelist
      $(input).attr("data-option-type-id", options.option_type.id)
    }

    if (options.clean_first) {
      $(input).val('')
    }

    var tagify = new Tagify(input, {
      pattern             : /^.{0,20}$/,           // Validate typed tag(s) by Regex. Here maximum chars length is defined as "20"
      delimiters          : ",",                   // add new tags when a comma character is entered
      keepInvalidTags     : false,                 // remove invalid tags
      editTags            : false,                 // disabled editing tags
      whitelist           : whitelist,
      dropdown : {
        enabled: 3,                                // show suggestion after 1 typed character
        classname: "tagify__inline__suggestions",  // use inline suggest not dropdown
        closeOnSelect: false,                      // still show suggest when added item
      },
      templates: {
        dropdownItemNoMatch: function(data) {
          return `<div class='${this.settings.classNames.dropdownItem}' tagifySuggestionIdx="noMatch" tabindex="0" role="option">
            No suggestion found for: <strong>${data.value}</strong>
          </div>`
        }
      }
    })

    $(input).siblings("tags.tagify").removeClass('d-none')

    tagify.on('add', function(e){
      if (e.detail.data.id == undefined) {
        $.ajax({
          beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
          type: "POST",
          url: $(input).data("post-url"),
          data: { option_value: { item_name: e.detail.data.value, option_type_id: $(input).data('option-type-id')} },
          success: function(data, textStatus, jqXHR) {
            var newWhiteList = whitelistObj(data)
            var currentValues = JSON.parse(tagify.DOM.originalInput.value)
                currentValues = currentValues.map(function(elm) {
                  if (elm.value == data.item_name) {
                    return newWhiteList
                  }

                  return elm
                })
            tagify.DOM.originalInput.value = JSON.stringify(currentValues);
            tagify.settings.whitelist = tagify.whitelist.concat(newWhiteList)
          },
          dataType: 'json'
        });
      };
      setTimeout(function() {
        checkVariantGenerated();
        initButtonVariant();
        initButtonSubmit()
      }, 500)
    });

    tagify.on('remove', function(e){
      setTimeout(function() {
        checkVariantGenerated();
        initButtonVariant();
        initButtonSubmit()
      }, 500)
    })
  }
  // TAGIFY END

  function buildVariantCombination() {
    var newVariant = [],
        variantOption = [];
    $.each($('.fields:not([style*="display: none"]) .variant_option_form'), function(e, elem){
      // var arr = $(elem).find('input.option_values_item_name').val().replaceAll(', ', ',').split(',').filter(checkBlank);
      var optionVal = $(elem).find('input.option_values_item_name').val()
      if (optionVal == undefined || optionVal == "") {
        var arr = []
      } else {
        var arr = JSON.parse(optionVal)
      };

      if (arr.length > 0) {
        // variantOption.push({ key: $(elem).find('.option_types_label_name').val(), value: arr.filter(checkBlank) })
        variantOption.push({ key: $(elem).find('.option_types_label_name').val(), value: arr })
      }
    });

    $.each(variantOption, function(e, option_obj){
      var option = option_obj.value;
      if (newVariant.length == 0) {
        $.each(option, function(e, value){
          var newObjOption = { key_value: {}, key: option_obj.key, value: value.value, value_obj: [value] }
          newObjOption.key_value[option_obj.key] = value.value
          newVariant.push(newObjOption)
        })
      } else {
        var updatedVariant = [];
        $.each(newVariant, function(e, value_obj){
          $.each(option, function(e, value_2){
            var objOption = { key_value: {...value_obj.key_value}, value: value_obj.value, value_obj: [...value_obj.value_obj] }
            objOption.value = objOption.value + ' / ' + value_2.value
            objOption.key_value[option_obj.key] = value_2.value
            objOption.value_obj.push(value_2)
            updatedVariant.push(objOption)
          })
        });
        newVariant = updatedVariant
      }
    });

    return newVariant
  }

  function hideInput(selector) {
    $(selector).addClass("d-none")
  };

  function hideVariantErrorMessage() {
    $("#alert-error-message").addClass("d-none");
    $(".error-message").addClass("d-none")
  }

  function createVariantForm(keepOldVariant = false) {
    var newVariant = buildVariantCombination();

    hideVariantErrorMessage();

    if (keepOldVariant) {
      cleanOldVariant(newVariant)

      $("#add_missing_variants").click()
    } else {
      clearCurrentVariant();
      $.each(newVariant, function(e, value_obj) {
        setTimeout(function() {
          generateVariantForm(e, value_obj)
        }, 50)
      });

      fixDuplicateVariantKey()
    }
  };

  function cleanOldVariant(newVariant) {
    if (newVariant == undefined) {
      newVariant = buildVariantCombination();
    };

    var newVariantNames = Array.from(newVariant.map(function(e, i){ return e.value }));
    var activeVariants  = Array.from($("#kt_ecommerce_variant_list .variant_name").map( function() {
                            return $(this).val()
                          }));
    var filteredVariant = activeVariants.filter(function(elm) {
                            return !newVariantNames.includes(elm)
                          });

    $.each($(VARIANT_NAME_INPUT_CL), function(idx, elm) {
      if (filteredVariant.includes($(elm).val())) {
        var closestFields = $(elm).closest('.fields');
        $(closestFields).find(REMOVE_NESTED_CL).data('no-confirmation', true);
        $(closestFields).find(REMOVE_NESTED_CL).click()
      }
    })
  }

  function generateVariantForm(e, value_obj) {
    var btnAddVariant = $("#kt_ecommerce_variant_list_wrap a[data-target='#kt_ecommerce_variant_list']")
        btnAddVariant.click()

    var variantDiv = $(VARIANT_DIV_CL)[e]
    $(variantDiv).find('.variant_name').val(value_obj.value)
    $(variantDiv).find('.variant_option_value_ids').val(value_obj.value_obj.map(function (e) { return e.id }).join(','))

    fillValueFromBase(variantDiv)
  }

  function fillValueFromBase(variantDiv) {
    if ($(HAVE_VARIANT_CHECKBOX_CL)[0].defaultChecked) { return }

    if ($("#inventory-base-price input").val() != undefined) {
      $(variantDiv).find('.variant_price').val(parseFloat($("#inventory-base-price input").val()))
    }
    if ($("#inventory-base-sku input").val() != undefined) {
      $(variantDiv).find('.variant_sku').val($("#inventory-base-sku input").val())
    }
    if ($("#inventory-base-weight input").val() != undefined) {
      $(variantDiv).find('.variant_weight').val(parseFloat($("#inventory-base-weight input").val()))
    }
    if ($("#inventory-base-quantity input").val() != undefined) {
      $(variantDiv).find('.variant_quantity').val(parseFloat($("#inventory-base-quantity input").val()))
    }
  }

  function checkDiffItems() {
    var productHaveVariant = $(HAVE_VARIANT_CHECKBOX_CL).is(':checked')
    if (!productHaveVariant) { return false }

    var itemName = Array.from($('.variant_option_form input.option_values_item_name').filter(function(){
      // return ($(this).data("current-items") == "" || $(this).val() != $(this).data("current-items"))
      var optionVal = $(this).val()
      if (optionVal == undefined || optionVal == "") {
        var val = []
      } else {
        var val = JSON.parse(optionVal)
      }

      return ($(this).data("current-items") == "" || !newCombinationSame(val, $(this).data("current-items")))
    }))

    return itemName.length > 0
  };

  function newCombinationSame(obj1, obj2) {
    if (obj1 == undefined || obj2 == undefined) { return false }
    if (obj1.length != obj2.length) { return false };

    var sortedObj1 = [...obj1].sort(sortIntCompare);
    var sortedObj2 = [...obj2].sort(sortIntCompare);

    var itsSame = true;
    $.each(sortedObj1, function(idx, elm) {
      if (!objectIsSame(elm, sortedObj2[idx])) {
        itsSame = false;
        return false
      }
    })

    return itsSame;
  }

  function sortIntCompare(a, b) {
    let ia = parseInt(a.id),
        ib = parseInt(b.id);

    if (ia < ib) {
        return 1;
    }
    if (ia > ib) {
        return -1;
    }
    return 0;
  }

  function objectIsSame(obj1, obj2) {
    var objIsSame = true;
    $.each(obj1, function(key, value) {
      if (value != obj2[key]) {
        objIsSame = false;
        return false;
      }
    });

    return objIsSame
  }

  function checkVariantGenerated() {
    var productHaveVariant = $(HAVE_VARIANT_CHECKBOX_CL).is(':checked')
    if (!productHaveVariant) { return true }

    var newVariant = buildVariantCombination();
    var variantDiv = $(VARIANT_DIV_CL);

    if (newVariant.length == 0) {
      $("#variant-cannot-blank").removeClass('d-none')
    } else if (variantDiv.length == 0) {
      $("#variant-need-rebuild").removeClass('d-none')
    } else if (newVariant.length != variantDiv.length) {
      $("#variant-options-diff").removeClass('d-none')
    } else if (!newVariantGenerated(variantDiv, newVariant)) {
      $("#variant-unused-option").removeClass('d-none')
    } else {
      hideVariantErrorMessage()
      return true
    };

    $("#alert-error-message").removeClass("d-none");
    return false
  }

  function newVariantGenerated(variantDiv, newVariant) {
    return variantDiv.find('.variant_name').filter(function (idx, elm) {
      return newVariant[0].value == $(elm).val()
    }).length > 0
  }

  function checkVariantNotGenerated() {
    return !checkVariantGenerated()
  }

  function clearCurrentVariant() {
    $.each($('.variants_form'), function() {
      // FOR NO NEED CONFIRMATION
      $(this).find(REMOVE_NESTED_CL).data('no-confirmation', true)
      $(this).find(REMOVE_NESTED_CL).click()
    })
  }

  function initVariantForm() {
    if ($(HAVE_VARIANT_CHECKBOX_CL).is(":checked")) {
      cleanOldVariant()
    }
  }

  function initButtonVariant() {
    if (checkDiffItems() || checkVariantNotGenerated()) {
      $(BUILD_VARIANT_BUTTON_CL).removeAttr('disabled')
      $(BUILD_VARIANT_BUTTON_CL).data('implement-variant', false)
    } else {
      $(BUILD_VARIANT_BUTTON_CL).attr('disabled', true)
      $(BUILD_VARIANT_BUTTON_CL).data('implement-variant', true)
    }
  }

  function initMissingVariant() {
    var productHaveVariant = $(HAVE_VARIANT_CHECKBOX_CL).is(':checked')
    if (!productHaveVariant) { return }

    var newVariant      = buildVariantCombination();
    var newVariantNames = Array.from(newVariant.map(function(e, i){ return e.value }))
    var activeVariants  = Array.from($("#kt_ecommerce_variant_list .variant_name").map( function() {
      return $(this).val()
    }))
    var inactiveVariants = deductArray(newVariantNames, activeVariants)

    $("#inactive_variants_link").addClass("d-none")
    if (arrayPresent(inactiveVariants)) {
      $("#inactive_variants_link").removeClass("d-none")
    }
  }

  function initButtonSubmit() {
    if (checkDiffItems() || checkVariantNotGenerated()) {
      if ($(BUILD_VARIANT_BUTTON_CL).data('implement-variant')) {
        enableSubmitButton()
      } else {
        $('#product_form_submit_button').attr('disabled', true)
      }
    } else {
      enableSubmitButton()
    }
  };

  function initAddOptionButton() {
    var activeOptionType = $("#kt_ecommerce_add_product_options .fields:not([style*='display: none']) .option_types_label_name");
    var activeOptionTypeField = $("#kt_ecommerce_add_product_options .fields:not([style*='display: none']) .option_types_label_name");
    if (activeOptionType.length >= MAX_OPTION_TYPE && activeOptionTypeField.length >= MAX_OPTION_TYPE) {
      hideAddOptionButton()
    } else {
      showAddOptionButton()
    }
  }

  function enableSubmitButton() {
    $('#product_form_submit_button').removeAttr('disabled')
  }

  function handleBuildVariant() {
    $(BUILD_VARIANT_BUTTON_CL).on('click', function(e) {
      if ($(this).data('create-record')) {
        createVariantForm();
        markVariantGenerated()
      } else {
        Swal.fire({
          text: "Are you sure want to reset the current variant items?",
          icon: "warning",
          showCancelButton: true,
          buttonsStyling: false,
          confirmButtonText: "Yes, rebuild variant!",
          cancelButtonText: "No, use current",
          customClass: {
            confirmButton: "btn btn-primary",
            cancelButton: "btn btn-active-light"
          }
        }).then(function (result) {
          if (result.value) {
            setTimeout(function (argument) {
              createVariantForm(true);
              markVariantGenerated()
            }, 500 )
          }
        });
      }
    });
  };

  function markVariantGenerated() {
    $(BUILD_VARIANT_BUTTON_CL).attr('data-implement-variant', true);
    $(VARIANT_ITEM_LIST_ID).removeClass('d-none')
    enableSubmitButton();
    hideVariantErrorMessage();
  }

  function handleResetVariant() {
    $('#reset-variant').on('click', function() {
      $.each($('#inventory-with-variant input'), function() {
        $(this).val(function() {
          return this.defaultValue;
        });
      })

      initButtonVariant();
      initButtonSubmit()
    })
  }

  function handlerVariantOptionRemoved() {
    $("body").on("click", ".remove_variant_option_link", function(e) {
      var fields = $(e.currentTarget).closest(".fields");
      var action = $(fields).find(REMOVE_NESTED_CL);

      Swal.fire({
        text: "Are you sure to remove this and rebuild variant items?",
        icon: "warning",
        showCancelButton: true,
        buttonsStyling: false,
        confirmButtonText: "Yes, remove and rebuild!",
        cancelButtonText: "No, cancel it",
        customClass: {
          confirmButton: "btn btn-primary",
          cancelButton: "btn btn-active-light"
        }
      }).then(function (result) {
        if (result.value) {
          action.data('no-confirmation', true);
          action.click();
          createVariantForm(true);
          showAddOptionButton();
          markVariantGenerated();
          var optionTypeElm = fields.find(".option_types_label_name");
          var newIds = deductArray($(OPTION_TYPE_IDS_CL).val().split(','), [optionTypeElm.attr("data-option-type-id")]);
          $(OPTION_TYPE_IDS_CL).val(newIds)
        }
      })
    })
  };

  function handlerVariantOptionAdded() {
    $("body").on("click", ".add_variant_option_link", function(e) {
      var activeOptionType = $("#kt_ecommerce_add_product_options .fields:not([style*='display: none']) .option_types_label_name");
      var activeOptionTypeField = $("#kt_ecommerce_add_product_options .fields:not([style*='display: none']) .option_types_label_name");
      if (activeOptionType.length < MAX_OPTION_TYPE && activeOptionTypeField.length < MAX_OPTION_TYPE) {
        var optionFormWrap = $("#kt_ecommerce_add_product_options_wrap");
        var action = $(optionFormWrap).find('.add_nested_fields');
        action.click();

        initAddOptionButton()
      } else {
        showAlert("Sorry, maximum option type has been reach. </br> Please remove option type or split your product to the new one")
      }
    })
  };

  function showAddOptionButton() {
    $(".add_variant_option_link").removeClass("d-none")
  }

  function hideAddOptionButton() {
    $(".add_variant_option_link").addClass("d-none")
  }

  function handlerAddMissingVariant() {
    $("#add_missing_variants").click(function() {
      var newVariant      = buildVariantCombination();
      var newVariantNames = Array.from(newVariant.map(function(e, i){ return e.value }))
      var activeVariants  = Array.from($(VARIANT_NAME_INPUT_CL).map( function() {
                              return $(this).val()
                            }))
      var inactiveVariants = deductArray(newVariantNames, activeVariants)
      var filteredVariant  = newVariant.filter(function(elm) {
                               return inactiveVariants.includes(elm.value)
                             })

      $.each(filteredVariant, function(e, value_obj) {
        if (inactiveVariants.includes(value_obj.value)) {
          setTimeout(function() {
            generateVariantForm(e + activeVariants.length, value_obj)
          }, 50)
        }
      });

      fixDuplicateVariantKey();

      $("#inactive_variants_link").addClass("d-none")
    })
  }

  function fixDuplicateVariantKey() {
    var variantNamesFields = $(VARIANT_NAME_INPUT_CL);

    var currentElm;
    var duplicateFields = Array.from(variantNamesFields.filter(function(_idx, e) {
      currentElm = $("#kt_ecommerce_variant_list .fields:not([style*='display: none']) [name='"+ $(e).attr('name') +"']");
      return currentElm.length > 1
    }))

    if (duplicateFields.length < 1) { return }

    var fieldsElm;
    duplicateFields.forEach(function(elm, idx) {
      fieldsElm = $(elm).closest(".fields");
      var inputELm, inputName, inputId, inputKey, newKey;

      inputKey = fieldsElm.find("input.variant_name").attr("id").split("_")
      inputKey = inputKey[inputKey.length - 2]
      newKey = parseInt(inputKey) * (idx + 1);
      $.each(fieldsElm.find("input"), function(idx_2, elm) {
        inputELm = $(elm);
        inputId = inputELm.attr("id");
        inputELm.attr("id", inputId.replace(inputKey, newKey));
        inputName = inputELm.attr("name");
        inputELm.attr("name", inputName.replace(inputKey, newKey));
      })
    })
  }

  function handleItemNameChanged() {
    $('body').on('keydown', 'input.option_values_item_name', function(){
      $(this).val('');

      var optionLabel = $(this).closest(".variant_option_form").find('.option_types_label_name')
      if (optionLabel.val() == '' || optionLabel.val() == undefined) {
        showAlert("You need to fill up option type first!")
      };

      return false
    })
  }

  function handleLabelNameChanged() {
    $('body').on('change', '.option_types_label_name', function(e){
      var optionTypeElm = $(this);
      var itemElm = optionTypeElm.closest(".variant_option_form").find('input.tagify_input');
      var sameLabelElm = $('.option_types_label_name').filter(function(idx, elm) {
        return $(elm).val() == optionTypeElm.val()
      })
      if (sameLabelElm.length > 1) {
        showAlert("Option Type has been used!");
        return
      }

      $.ajax({
        beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
        type: "GET",
        url: $(this).data("get-url"),
        data: { label_name: $(this).val() },
        success: function(data, textStatus, jqXHR) {
          var whitelist = data.option_values.map(function(elm){
            return whitelistObj(elm)
          })
          if ($(OPTION_TYPE_IDS_CL).val() == undefined || $(OPTION_TYPE_IDS_CL).val() == "") {
            $(OPTION_TYPE_IDS_CL).val(data.option_type.id)
          } else {
            $(OPTION_TYPE_IDS_CL).val($(OPTION_TYPE_IDS_CL).val().split(',').concat(data.option_type.id))
          };
          optionTypeElm.attr("data-option-type-id", data.option_type.id)

          var fields             = itemElm.closest('.fields');
          var tags_tagify_input  = fields.find('tags.tagify_input');
          if (tags_tagify_input.length > 0) {
            itemElm.addClass('d-none');
            tags_tagify_input.addClass('d-none');

            var addOptValButton = itemElm.closest('.variant_option_form').find('.add_nested_fields');
                addOptValButton.click();
            var newOptValueElm = itemElm.closest('.variant_option_form').find('input.tagify_input:not(".d-none")');
            initTagify(newOptValueElm[0], { whitelist: whitelist, option_type: data.option_type, clean_first: true })

            itemElm.closest(".fields").remove();
          } else {
          initTagify(itemElm[0], { whitelist: whitelist, option_type: data.option_type, clean_first: true })
          }
        },
        dataType: 'json'
      });
    })
  }

  function whitelistObj(optionValueObj) {
    return {
      "value": optionValueObj.item_name,
      "item_name": optionValueObj.item_name,
      "id": optionValueObj.id
    }
  }

  function handleVariantType() {
    var productHaveVariant = $(HAVE_VARIANT_CHECKBOX_CL);
    $(productHaveVariant).change(function() {
      if ($(this).is(':checked')) {
        hideSingleVariant(productHaveVariant)
        hideInput(INV_WO_VARIANT_ID);
        hideInput("#inventory-base-price[data-edit-record='true']");
        $(VARIANT_ITEM_LIST_ID).removeClass('d-none');

        $(INV_WITH_VARIANT_ID).removeClass('d-none');
        initButtonVariant()
      } else {
        hideInput(INV_WITH_VARIANT_ID)
        $(VARIANT_ITEM_LIST_ID).addClass('d-none');

        $("#inventory-base-price[data-edit-record='true']").removeClass('d-none');
        $(INV_WO_VARIANT_ID).removeClass('d-none')
      }
      initButtonSubmit()
    })
  };

  function hideSingleVariant(productHaveVariant) {
    if (!productHaveVariant[0].defaultChecked) {
      var fieldsElm = $("#kt_ecommerce_variant_list .fields:not([style*='display: none'])").filter(function(idx, elm){
          return $(elm).find(" .variant_name").val() == ""
      })
      fieldsElm.addClass('d-none')
    }
  }

  function handleRemoveImage() {
    $('body').on('click', '.remove-product-image', function(e){
      var destroy_field = document.createElement("input");
      destroy_field.setAttribute("class", "d-none");
      destroy_field.setAttribute("name", `product[product_photos_attributes][${$(this).data('id')}][_destroy]`);
      destroy_field.setAttribute('value',true);
      $( ".upload-preview" ).append( destroy_field );

      var id_field = document.createElement("input");
      id_field.setAttribute("class", "d-none");
      id_field.setAttribute("name", `product[product_photos_attributes][${$(this).data('id')}][id]`);
      id_field.setAttribute('value',$(this).data('id'));

      $( ".upload-preview" ).append( id_field );
      $('#product-image-' + $(this).data('id')).remove();
      $(".tooltip").hide();
    });

    $('body').on('click', '.remove-new-product-image', function(e){
      $('#product-image-' + $(this).data('id')).remove();
      $('.field-image-' + $(this).data('id')).remove();
    });
  };

  function showAlert(message) {
    Swal.fire({
      html: message,
      icon: "error",
      buttonsStyling: false,
      confirmButtonText: "Ok, got it!",
      customClass: {
        confirmButton: "btn btn-primary"
      }
    });
  }

  function handleSubmitProductForm() {
    let $validator;

    // Get elements
    const form = document.getElementById('product_form');
    const submitButton = document.getElementById('product_form_submit_button');

    // Init form validation rules. For more info check the FormValidation plugin's official documentation:https://formvalidation.io/
    $validator = FormValidation.formValidation(
      form,
      {
        fields: {
          'product[name]': {
            validators: {
              notEmpty: {
                message: 'Product name is required'
              }
            }
          },
        },
        plugins: {
          trigger: new FormValidation.plugins.Trigger(),
          bootstrap: new FormValidation.plugins.Bootstrap5({
            rowSelector: '.fv-row',
            eleInvalidClass: '',
            eleValidClass: ''
          })
        }
      }
    );

    function addFieldValid(field_name, message) {
      if (message == undefined) { message = "this field is required" }
      $validator.addField(field_name, {
        validators: {
          notEmpty: {
            message: message
          }
        }
      });
    }

    function removeFieldValid(field_name) {
      if ($validator.getFields()[field_name] !== undefined) {
        $validator.removeField(field_name);
      }
    }

    submitButton.addEventListener('click', e => {
      e.preventDefault();
      // begin VARIANT ERROR MESSAGE
      hideVariantErrorMessage();
      // end VARIANT ERROR MESSAGE

      // begin INITIALIZE VARIABLE
      var validVariant = checkVariantGenerated();
      var productHaveVariant = $(HAVE_VARIANT_CHECKBOX_CL).is(':checked')
      // end INITIALIZE VARIABLE

      if (productHaveVariant) {
        // remove validation on not variant field
        var inputs = $(INV_WO_VARIANT_INPUT_ID)
        $.each(inputs, function(_idx, elm) {
          removeFieldValid($(elm).attr('name'))
        })

        var inputs = $(INV_WITH_VARIANT_INPUT_ID)
        $.each(inputs, function(_idx, elm) {
          if ($(elm).closest('[style*="display: none"]').length == 0) {
            addFieldValid($(elm).attr('name'), $(elm).data("error-message"))
          }
        })
      } else {
        // remove validation on variant field
        var inputs = $(INV_WITH_VARIANT_INPUT_ID)
        $.each(inputs, function(_idx, elm) {
          if ($(elm).closest('[style*="display: none"]').length == 0) {
            removeFieldValid($(elm).attr('name'))
          }
        })

        // remove all variant field
        if ($(HAVE_VARIANT_CHECKBOX_CL)[0].defaultChecked || $(submitButton).data('new-record')) {
          var removeLink = $(INV_WITH_VARIANT_ID + ' ' + REMOVE_NESTED_CL + ', ' + VARIANT_ITEM_LIST_ID + ' ' + REMOVE_NESTED_CL)
          $.each(removeLink, function(_idx, elm) {
            $(elm).data('no-confirmation', true);
            $(elm).click()
          })
        };

        $(OPTION_TYPE_IDS_CL).val('')

        var inputs = $(INV_WO_VARIANT_INPUT_ID)
        $.each(inputs, function(_idx, elm) {
          addFieldValid($(elm).attr('name'), $(elm).data("error-message"))
        })
      }

      // begin validation multi language input
      var multiLanguageInputs = $('input.multiple-language-input[data-required="true"]');
      $.each(multiLanguageInputs, function(_idx, elm) {
        addFieldValid($(elm).attr('name'));
      })
      // end validation multi language input

      $validator.validate().then(function (status) {
        if (status == 'Valid') {
          if (productHaveVariant) {
            if (validVariant) {
              form.submit()
              submitButton.setAttribute("data-kt-indicator", "on")
              submitButton.disabled = true;
            } else {
              showAlert("Sorry, looks like there are some errors detected, please try again. <br/><br/>Please note that there may be errors in the <strong>General</strong> or <strong>Inventory</strong> tabs")
            }
          } else {
            form.submit()
            submitButton.setAttribute("data-kt-indicator", "on")
            submitButton.disabled = true;
          }
        } else {
          showAlert("Sorry, looks like there are some errors detected, please try again. <br/><br/>Please note that there may be errors in the <strong>General</strong> or <strong>Inventory</strong> tabs")
        }
      });
    })
  }

  // additional
  function deductArray(currentArray, deductArray) {
    return currentArray.filter(function(elm){ return !deductArray.includes(elm) })
  };

  function arrayPresent(array) { return array.length > 0 };

  function checkBlank(value){ return value !== '' };
  // end additional
  // VARIANTS JS

  // Public methods
  return {
    init: function () {
      if(!document.getElementById('product_form')){
        return
      };

      initiateTagify();
      initAddOptionButton();
      initVariantForm();
      initButtonVariant();
      initMissingVariant();
      initButtonSubmit();

      checkVariantGenerated()
      handleBuildVariant();
      handleResetVariant();
      handlerVariantOptionRemoved();
      handlerVariantOptionAdded();
      handlerAddMissingVariant();
      handleItemNameChanged();
      handleLabelNameChanged()
      handleVariantType();
      handleRemoveImage();
      handleSubmitProductForm()

      // handleDiscount();
      // handleShipping();
    }
  };
}();

// On document ready
KTUtil.onDOMContentLoaded(function () {
  KTAppEcommerceSaveProduct.init();
});
