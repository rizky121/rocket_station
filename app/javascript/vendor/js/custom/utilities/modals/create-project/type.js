"use strict";

import { KTModalCreateProject } from "vendor/js/custom/utilities/modals/create-project/main"

var KTModalCreateProjectType = (function () {
  var e, t, o, r;
  return {
    init: function () {
      (o = KTModalCreateProject.getForm()),
        (r = KTModalCreateProject.getStepperObj()),
        (e = KTModalCreateProject.getStepper().querySelector(
          '[data-kt-element="type-next"]'
        )),
        (t = FormValidation.formValidation(o, {
          fields: {
            project_type: {
              validators: { notEmpty: { message: "Project type is required" } },
            },
          },
          plugins: {
            trigger: new FormValidation.plugins.Trigger(),
            bootstrap: new FormValidation.plugins.Bootstrap5({
              rowSelector: ".fv-row",
              eleInvalidClass: "",
              eleValidClass: "",
            }),
          },
        })),
        e.addEventListener("click", function (o) {
          o.preventDefault(),
            (e.disabled = !0),
            t &&
              t.validate().then(function (t) {
                console.log("validated!"),
                  o.preventDefault(),
                  "Valid" == t
                    ? (e.setAttribute("data-kt-indicator", "on"),
                      setTimeout(function () {
                        e.removeAttribute("data-kt-indicator"),
                          (e.disabled = !1),
                          r.goNext();
                      }, 1e3))
                    : ((e.disabled = !1),
                      Swal.fire({
                        text: "Sorry, looks like there are some errors detected, please try again.",
                        icon: "error",
                        buttonsStyling: !1,
                        confirmButtonText: "Ok, got it!",
                        customClass: { confirmButton: "btn btn-primary" },
                      }));
              });
        });
    },
  };
})();

export { KTModalCreateProjectType as KTModalCreateProjectType }

// // Declare KTModalCreateProjectType for Webpack support
// if (typeof module !== 'undefined' && typeof module.exports !== 'undefined') {
//   module.exports = KTModalCreateProjectType;
// } 

// export default KTModalCreateProjectType;
