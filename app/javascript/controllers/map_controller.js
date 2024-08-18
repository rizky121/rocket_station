import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    latitude: Number,
    longitude: Number,
    mapLoaded: { type: Boolean, default: false },
    getCurrent: { type: Boolean, default: false },
    changeMarker: { type: Boolean, default: false },
    onlyShowMap: { type: Boolean, default: true },
  }

  connect() {
    this.initializeMap()
  }

  initializeMap() {
    if (typeof google === 'undefined' || this.map) return;

    if (this.getCurrentValue) {
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(this.setCurrentPosition.bind(this), this.showError);
      } else {
        alert("Geolocation is not supported by this browser.");
      }
    } else {
      this.buildMap()
    }
  }

  setCurrentPosition(position) {
    this.latitudeValue = position.coords.latitude
    this.longitudeValue = position.coords.longitude

    this.buildMap()

    $('.mark_attendance_toggle').removeClass('d-none')
  }

  showError(error) {
    switch(error.code) {
      case error.PERMISSION_DENIED:
        alert("User denied the request for Geolocation.")
        break;
      case error.POSITION_UNAVAILABLE:
        alert("Location information is unavailable.")
        break;
      case error.TIMEOUT:
        alert("The request to get user location timed out.")
        break;
      case error.UNKNOWN_ERROR:
        alert("An unknown error occurred.")
        break;
    }
    $('.mark_attendance_toggle').remove()
  }

  buildMap() {
    if (this.latitudeValue == undefined || this.longitudeValue == undefined) {
      return
    }
  
    // Map display configuration (fonts, etc)
    var head = document.getElementsByTagName( 'head' )[0];
    var insertBefore = head.insertBefore;
    head.insertBefore = function( newElement, referenceElement ) {
      if ( newElement.href && newElement.href.indexOf( 'https://fonts.googleapis.com/css?family=Roboto' ) === 0 ) {
        return;
      }
      insertBefore.call( head, newElement, referenceElement );
    };
  
    // begin::Map initializer
    var map = new google.maps.Map(document.getElementById('map'),{
      center: new google.maps.LatLng(this.latitudeValue, this.longitudeValue),
      zoom: 15
    });
  
    this.mapLoadedValue = true;
  
    var infowindow = new google.maps.InfoWindow({ 
      size: new google.maps.Size(150,50)
    });
    // end::Map initializer
  
    if(this.mapTag.hasClass('input-map')){
      // begin::MARK CURRENT LOCATION
      var marker = new google.maps.Marker({
        position: new google.maps.LatLng(this.latitudeValue, this.longitudeValue),
        map: map,
        zIndex: Math.round(this.latitudeValue*-100000)<<5
      });
  
      getAddress(this.latitudeValue, this.longitudeValue)
      // end::MARK CURRENT LOCATION
  
      function createMarker(latlng, name) {
        var marker = new google.maps.Marker({
          position: latlng,
          map: map,
          zIndex: Math.round(latlng.lat()*-100000)<<5
        });
  
        return marker;
      }
  
      function showAddress(address) {
        google.maps.event.addListener(marker, 'click', function() {
          infowindow.setContent(address); 
          infowindow.open(map, marker);
        });
        google.maps.event.trigger(marker, 'click');    
      }
  
      function getAddress(latitude, longitude, change_address){
        if (change_address == undefined) {
          var change_address = true;
        }
        // url: "https://maps.googleapis.com/maps/api/geocode/json?latlng="+latitude+","+longitude+"&key=AIzaSyDo2RlTZEs8HwB3G2_lyilFAyeffFAH66Q",
        $.ajax({
          url: `https://maps.googleapis.com/maps/api/geocode/json?latlng=${latitude},${longitude}&key=AIzaSyDo2RlTZEs8HwB3G2_lyilFAyeffFAH66Q`,
          success: function(response){
            var address = response["results"][0]["formatted_address"]
  
            showAddress(address)
            if (change_address) {
              if (this.onlyShowMapValue) {
                $('.selected-address').text(address)
              } else {
                $('input[name="selected-address"]').val(address)
              }
            }
          }
        });
  
        $('#latitude').val(latitude)
        $('#longitude').val(longitude)
      }
  
      google.maps.event.addListener(map, 'click', function() {
        infowindow.close();
      });
  
      if (this.changeMarkerValue) {
        google.maps.event.addListener(map, 'click', function(event) {
          if (marker) {
            marker.setMap(null);
            marker = null;
          }
  
          var latitude = event.latLng.lat()
          var longitude = event.latLng.lng()
  
          getAddress(latitude, longitude);
          $('#custom-marker').val('true');
  
          marker = createMarker(event.latLng, "name");
        });
      }

      if (!this.onlyShowMapValue) {
        searchBoxMaps(map, marker)
      }
  
      function searchBoxMaps(map, marker) {
        var pacInput = document.getElementById('pac-input');
        if (pacInput == null) { return };
  
        var searchBox = new google.maps.places.SearchBox(pacInput);
        map.controls[google.maps.ControlPosition.TOP_CENTER].push(document.getElementById('pac-input'));
        google.maps.event.addListener(searchBox, 'places_changed', function(){
          searchBox.set('map', null);
  
          var places = searchBox.getPlaces();
  
          var bounds = new google.maps.LatLngBounds();
          var i, place;
          for (i = 0; place = places[i]; i++) {
            (function(place) {
              if (marker) {
                marker.setMap(null);
                marker = null;
              }
  
              var latitude = place.geometry.location.lat()
              var longitude = place.geometry.location.lng()
  
              getAddress(latitude, longitude)
  
              marker = new google.maps.Marker({
                position: place.geometry.location
              });
  
              marker.bindTo('map', searchBox, 'map');
  
              google.maps.event.addListener(marker, 'map_changed', function() {
                if (!this.getMap()) {
                  this.unbindAll();
                }
              });
  
              bounds.extend(place.geometry.location);
  
            }(place));
          }
  
          map.fitBounds(bounds);
          searchBox.set('map', map);
          map.setZoom(Math.min(map.getZoom(),15));
        });
      }
    }
  }

  get mapTag() {
    return $(this.element)
  }
}
