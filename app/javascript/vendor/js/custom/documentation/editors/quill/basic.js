
"use strict";

import KTUtil from 'vendor/js/plugins/global/util';

var KTFormsQuillBasic = {
  init: function () {
    var inputs = $(".quill-editor");
    if (inputs.length != 0) {
      $.each(inputs, function (i, input) {
        var id = $(input).attr("id");
        var inputType = $(input).data("input-type");
        var inputField = $(`${inputType}#${id}`);
        var placeholder = $(input).data("placeholder");
        // var form = inputField.get(0).form;
        var isInitilized = $(input).attr('data-init');
        var quill;
        if (isInitilized != "true") {
          quill = new Quill(`.quill-editor#${id}`, {
            modules: {
              toolbar: [
                [{ header: [1, 2, !1] }],
                ["bold", "italic", "underline", "strike"],
                [
                  {
                    color: [
                      "#000000",
                      "#e60000",
                      "#ff9900",
                      "#ffff00",
                      "#008a00",
                      "#0066cc",
                      "#9933ff",
                      "#ffffff",
                      "#facccc",
                      "#ffebcc",
                      "#ffffcc",
                      "#cce8cc",
                      "#cce0f5",
                      "#ebd6ff",
                      "#bbbbbb",
                      "#f06666",
                      "#ffc266",
                      "#ffff66",
                      "#66b966",
                      "#66a3e0",
                      "#c285ff",
                      "#888888",
                      "#a10000",
                      "#b26b00",
                      "#b2b200",
                      "#006100",
                      "#0047b2",
                      "#6b24b2",
                      "#444444",
                      "#5c0000",
                      "#663d00",
                      "#666600",
                      "#003700",
                      "#002966",
                      "#3d1466",
                    ],
                  },
                  {
                    background: [
                      "#000000",
                      "#e60000",
                      "#ff9900",
                      "#ffff00",
                      "#008a00",
                      "#0066cc",
                      "#9933ff",
                      "#ffffff",
                      "#facccc",
                      "#ffebcc",
                      "#ffffcc",
                      "#cce8cc",
                      "#cce0f5",
                      "#ebd6ff",
                      "#bbbbbb",
                      "#f06666",
                      "#ffc266",
                      "#ffff66",
                      "#66b966",
                      "#66a3e0",
                      "#c285ff",
                      "#888888",
                      "#a10000",
                      "#b26b00",
                      "#b2b200",
                      "#006100",
                      "#0047b2",
                      "#6b24b2",
                      "#444444",
                      "#5c0000",
                      "#663d00",
                      "#666600",
                      "#003700",
                      "#002966",
                      "#3d1466",
                      "custom-color",
                    ],
                  },
                ],
                ["blockquote", "code-block", { list: "ordered" }, { list: "bullet" }],
                [
                  { align: "" },
                  { align: "center" },
                  { align: "right" },
                  { align: "justify" },
                ],
              ],
            },
            placeholder: placeholder || "Type your text here...",
            theme: "snow",
          });
          $(input).attr('data-init', true)
        }
        // Fill inputField when text editor changed
        if (quill != undefined) {
          quill.on("text-change", function (delta, oldDelta, source) {
            if (!$($(input).find(".ql-editor")).hasClass('text-dark')) {
              $($(input).find(".ql-editor")).addClass('text-dark')
            }
  
            if (source == "user") {
              var value = $(input).find(".ql-editor").html();
  
              // check if quill editor blank
              if (quill.getLength() <= 1) {
                inputField.val("");
              } else {
                inputField.val(value);
              }
            }
          });
        }

        // Fill text editor if inputField not blank
        if (inputField.length > 0) {
          $(input).find(".ql-editor").html(inputField.val());
        }
      });
    }
  },
};

window.initQuill = KTFormsQuillBasic.init;

KTUtil.onDOMContentLoaded(function () {
  KTFormsQuillBasic.init();
});
