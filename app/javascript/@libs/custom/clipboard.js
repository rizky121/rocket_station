"use strict"

import ClipboardJS from "clipboard";

var KTClipboard = {
  init: function () {
    var buttons = $(".clipboard-btn");

    if (buttons.length > 0) {
      $.each(buttons, function(i, btn) {
        // Select elements
        var target = $($(btn).data('clipboard-target'));
  
        // Init clipboard -- for more info, please read the offical documentation: https://clipboardjs.com/
        var clipboard = new ClipboardJS(btn, {
            target: target,
            text: function() {
                return target.value;
            }
        });
  
        // Success action handler
        clipboard.on('success', function(e) {
            const currentLabel = btn.innerHTML;
  
            // Exit label update when already in progress
            if(btn.innerHTML === 'Copied!'){
                return;
            }
  
            // Update btn label
            btn.innerHTML = 'Copied!';
  
            // Revert btn label after 3 seconds
            setTimeout(function(){
                btn.innerHTML = currentLabel;
            }, 3000)
        });
      })
    }
  }
}

KTUtil.onDOMContentLoaded(function () {
  KTClipboard.init();
});