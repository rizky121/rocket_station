function locationSelection() {
  $("#select-country").change(function () {
    var set_state_url = $(this).data('url');
    var country_id = this.value;

    $.ajax({
      dataType: 'script',
      url: set_state_url,
      data: {
        country_id: country_id
      },
    })
  });

  $("#select-state").change(function () {
    var set_city_url = $(this).data('url');
    var state_id = this.value;

    $.ajax({
      dataType: 'script',
      url: set_city_url,
      data: {
        state_id: state_id
      },
    })
  });
}

document.addEventListener('turbo:load', function() {
  locationSelection();
})

window.locationSelection = locationSelection;
