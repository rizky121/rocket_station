import KTUtil from "vendor/js/components/util"
import KTBlockUI from "vendor/js/components/blockui"
import KTCookie from 'vendor/js/components/cookie'
import KTDialer from 'vendor/js/components/dialer'
import KTDrawer from 'vendor/js/components/drawer'
import KTEventHandler from 'vendor/js/components/event-handler'
import KTFeedback from 'vendor/js/components/feedback'
import KTImageInput from 'vendor/js/components/image-input'
import KTMenu from 'vendor/js/components/menu'
import KTPasswordMeter from 'vendor/js/components/password-meter'
import KTScroll from 'vendor/js/components/scroll'
import KTScrolltop from 'vendor/js/components/scrolltop'
import KTSearch from 'vendor/js/components/search'
import KTStepper from 'vendor/js/components/stepper'
import KTSticky from 'vendor/js/components/sticky'
import KTSwapper from 'vendor/js/components/swapper'
import KTToggle from 'vendor/js/components/toggle'
import KTAppChat from "vendor/js/custom/apps/chat/chat"
import KTDraggableMultiple from "vendor/js/custom/documentation/general/draggable/multiple-containers"
import KTFormsDropzoneJS from "vendor/js/custom/documentation/forms/dropzonejs"
import KTTimelineWidget4 from "vendor/js/components/timeline-widget4"
import "vendor/js/custom/documentation/general/toastr"

window.KTUtil = KTUtil
window.KTEventHandler = KTEventHandler
window.KTBlockUI = KTBlockUI
window.KTCookie = KTCookie
window.KTDialer = KTDialer
window.KTDrawer = KTDrawer
window.KTFeedback = KTFeedback
window.KTImageInput = KTImageInput
window.KTMenu = KTMenu
window.KTPasswordMeter = KTPasswordMeter
window.KTScroll = KTScroll
window.KTScrolltop = KTScrolltop
window.KTSearch = KTSearch
window.KTStepper = KTStepper
window.KTSticky = KTSticky
window.KTSwapper = KTSwapper
window.KTToggle = KTToggle
window.KTAppChat = KTAppChat
window.KTDraggableMultiple = KTDraggableMultiple
window.KTFormsDropzoneJS = KTFormsDropzoneJS
window.KTTimelineWidget4 = KTTimelineWidget4

window.KTMenu.initGlobalHandlers();

document.addEventListener('turbo:load', () => {
  window.KTToggle.init();

  var elJKanban = document.getElementById("kt_docs_jkanban_rich");
  if (elJKanban == undefined) {
    window.KTMenu.createInstances();
  }
});
