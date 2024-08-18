import KTApp from 'vendor/js/layout/app'
import KTLayoutAside from 'vendor/js/layout/aside'
import KTLayoutSearch from 'vendor/js/layout/search'
import KTLayoutToolbar from 'vendor/js/layout/toolbar'

window.KTApp = KTApp
window.KTLayoutAside = KTLayoutAside
window.KTLayoutSearch = KTLayoutSearch
window.KTLayoutToolbar = KTLayoutToolbar

document.addEventListener('turbo:load', function() {
  KTApp.init();
  KTApp.initPageLoader();
  KTLayoutAside.init();
  KTLayoutSearch.init();
  KTLayoutToolbar.init();
});
