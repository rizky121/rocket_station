import "vendor/js/custom/documentation/editors/quill/basic"
import "vendor/js/custom/documentation/charts/apexcharts"
import "vendor/js/custom/documentation/base/toasts"
import "vendor/js/custom/documentation/general/jkanban/rich"
import "vendor/js/custom/documentation/general/draggable/multiple-containers"
import "vendor/js/custom/documentation/forms/daterangepicker"
import "vendor/js/widgets.bundle"
import "vendor/js/custom/widgets"
import "vendor/js/custom/form"
import "vendor/js/custom/admin_promotion"
import "vendor/js/custom/location"
import "vendor/js/custom/event_gallery"
import "vendor/js/custom/announcement_form"
import "vendor/js/custom/content_broadcast"
import "vendor/js/custom/event_participant"
import "vendor/js/custom/apps/chat/chat"
import "vendor/js/custom/apps/ecommerce/catalog/save-product"
import "vendor/js/custom/apps/sales/cart"
import "vendor/js/custom/pwp_group_form"
import "vendor/js/custom/utilities/modals/upgrade-plan"
import "vendor/js/custom/utilities/modals/create-app"
import "vendor/js/custom/utilities/modals/users-search"
import "vendor/js/custom/utilities/modals/create-event"
import "vendor/js/custom/utilities/modals/create-account"
import "vendor/js/custom/utilities/modals/create-project"
import "vendor/js/custom/system_setting"
import "vendor/js/custom/theme_mode"
import "@libs/custom/clipboard"
import "@libs/gem/nested_form"
import "@libs/custom/global"
import "@libs/custom/event_record"
import imageMultiUpload from "@libs/custom/imageMultiUpload"
import imageProductUpload from "@libs/custom/imageProductUpload"
import eventImageUpload from "@libs/custom/eventImageUpload"
import fileMultiUpload from "@libs/custom/fileMultiUpload"
import eventFileUpload from "@libs/custom/eventFileUpload"


document.addEventListener('turbo:load', () => {
  document.querySelectorAll('.upload-multi-image').forEach(fileInput => {
    imageMultiUpload(fileInput)
  })

  document.querySelectorAll('.upload-product-image').forEach(fileInput => {
    imageProductUpload(fileInput)
  })

  document.querySelectorAll('.upload-event-image').forEach(fileInput => {
    eventImageUpload(fileInput)
  })

  document.querySelectorAll('.upload-multi-file').forEach(docInput => {
    fileMultiUpload(docInput)
  })

  document.querySelectorAll('.upload-event-file').forEach(docInput => {
    eventFileUpload(docInput)
  })

  $('.filter-user').click(function(e){
    $(this).toggleClass('active')
    console.log(e)
  })
  
  $('.btn-sorting').click(function(e){
    $('.btn-sorting').removeClass('active')
    $(this).toggleClass('active')
    console.log(e)
  })

  $('.btn-task-sort').click(function(e){
    $('.btn-task-sort').removeClass('active')
    console.log(e)
    $(this).toggleClass('active')
  })

  $('.form-repeater').repeater({
    initEmpty: false,

    defaultValues: {
        'text-input': 'foo'
    },

    show: function () {
      KTApp.initSelect2();
      $('.select2-selection').addClass('form-select fw-bolder');
      $(this).slideDown();
    },

    hide: function (deleteElement) {
        $(this).slideUp(deleteElement);
    }
  });

  $('.btn-collapsible-standup').click(function(){
    var collapsibeStandup = $(this).parents('.standup-item').find('.collapsible-standup')
    var siblingsStandup = $(this).parents('.standup-item').siblings().find('.collapsible-standup')
    var siblingsDropdownIcon = $(this).parents('.standup-item').siblings().find('.dropdown-icon')
    var dropdownIcon = $(this).find('.dropdown-icon')
    dropdownIcon.toggleClass('active')
    siblingsDropdownIcon.removeClass('active')
    siblingsStandup.slideUp()
    collapsibeStandup.slideToggle()
  })

  $('.btn-collapsible-report').click(function(){
    var collapsibeReport = $(this).parents('.report-item').find('.collapsible-report')
    var siblingsReport = $(this).parents('.report-item').siblings().find('.collapsible-report')
    var siblingsDropdownIcon = $(this).parents('.report-item').siblings().find('.dropdown-icon')
    var dropdownIcon = $(this).find('.dropdown-icon')
    dropdownIcon.toggleClass('active')
    siblingsDropdownIcon.removeClass('active')
    siblingsReport.slideUp()
    collapsibeReport.slideToggle()
  })

  $('.btn-next-workspace').click(function(){
    var currentTabActive = $(this).parents('.modal-body').find('.nav-tabs > .nav-item > .active').closest('li')
    var nextTab = currentTabActive.next('li').find('a')
    var tabClick = new bootstrap.Tab(nextTab);
    tabClick.show();
  });

  $('.btn-previous-workspace').click(function(){
    var currentTabActive = $(this).parents('.modal-body').find('.nav-tabs > .nav-item > .active').closest('li')
    var nextTab = currentTabActive.prev('li').find('a')
    var tabClick = new bootstrap.Tab(nextTab);
    tabClick.show();
  });

  $('.btn-collapsible-sidebar').click(function(){
    $('.page.launcher').toggleClass('sidebar-enabled sidebar-disabled')
    $('.sidebar').toggleClass('hidden')
  })

  $('.invite-team').click(function(){
    setTimeout(()=>{
     var currentTabActive = $(this).parents('body').find('#modals').find('#modal-workspace-form').find('.modal-body').find('.nav-tabs > .nav-item > .active').closest('li');
     var nextTab = currentTabActive.next('li').find('a');
     var moveTab = new bootstrap.Tab(nextTab);
     moveTab.show()
    }, 100)
  })

  // $('.menu-settings').click(function(){
  //   setTimeout(()=>{
  //     var currentTabActive = $(this).parents('body').find('#modals').find('#modal-profile').find('.modal-body').find('.nav-tabs');
  //     var nextTab = currentTabActive.find('.nav-item').eq(5).find('a')
  //     var moveTab = new bootstrap.Tab(nextTab);
  //     moveTab.show()
  //   }, 200)
  // })

  $('.edit-user-profile, .menu-settings').click(function(){
    setTimeout(()=>{
      var currentTabActive = $(this).parents('body').find('#modals').find('#modal-profile').find('.modal-body').find('.nav-tabs');
      var nextTab = currentTabActive.find('.nav-item').eq(2).find('a')
      var moveTab = new bootstrap.Tab(nextTab);
      moveTab.show()
    }, 200)
  })

  $('.menu-user-profile').click(function(){
    setTimeout(()=>{
      var currentTabActive = $(this).parents('body').find('#modals').find('#modal-profile').find('.modal-body').find('.nav-tabs');
      var nextTab = currentTabActive.find('.nav-item').eq(0).find('a')
      var moveTab = new bootstrap.Tab(nextTab);
      moveTab.show()
    }, 200)
  })

  $('.custom-collapsible').each(function(){
    $(this).click(function(){
      $(this).find('.dropdown-icon').toggleClass('active')
      $(this).next().slideToggle()
    })
  })
});
