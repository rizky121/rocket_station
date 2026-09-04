import jQuery from "jquery"
import "vendor/js/plugins/bootstrap/bootstrap.bundle.min"
import "vendor/js/plugins/popperjs/popperjs.min"
import "bootstrap/js/dist/carousel"
import "countup.js"
import flatpickr from "flatpickr"
import toastr from "toastr";

// Init event for google maps
window.initMap = function (...args) {
  const event = document.createEvent("Events")
  event.initEvent("google-maps-callback", true, true)
  event.args = args
  window.dispatchEvent(event)
}

window.$ = window.jQuery = jQuery
window.toastr = toastr
window.flatpickr = flatpickr