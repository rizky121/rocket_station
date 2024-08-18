document.addEventListener('turbo:load', function() {
  $(".btn-submit").click(function () {
    if (!$(".announcement-tab").first().hasClass("active")) {
      change_tab_focus()
    }
  });
})

function change_tab_focus() {
  var currentActive = $(".language-tab").find(".nav-link.active");
  var requiredLang = $(".language-tab").find(">:first-child").find(".nav-link");
  
  if (currentActive.attr("href") != requiredLang.attr("href")) {
    currentActive.removeClass("active");
    requiredLang.addClass("active");
  }

  $(`.announcement-tab${requiredLang.attr("href")}`).addClass(["active", "show"]);
  $(`.announcement-tab${currentActive.attr("href")}`).removeClass(["active", "show"]);
}
