"use strict";

import { KTModalCreateProjectType } from "vendor/js/custom/utilities/modals/create-project/type"
import { KTModalCreateProjectBudget } from "vendor/js/custom/utilities/modals/create-project/budget"
import { KTModalCreateProjectSettings } from "vendor/js/custom/utilities/modals/create-project/settings"
import { KTModalCreateProjectTeam } from "vendor/js/custom/utilities/modals/create-project/team"
import { KTModalCreateProjectTargets } from "vendor/js/custom/utilities/modals/create-project/targets"
import { KTModalCreateProjectFiles } from "vendor/js/custom/utilities/modals/create-project/files"
import { KTModalCreateProjectComplete } from "vendor/js/custom/utilities/modals/create-project/complete"

var KTModalCreateProject = (function () {
  var e, t, o;
  return {
    init: function () {
      (e = document.querySelector("#kt_modal_create_project_stepper")),
        (o = document.querySelector("#kt_modal_create_project_form")),
        (t = new KTStepper(e));
    },
    getStepperObj: function () {
      return t;
    },
    getStepper: function () {
      return e;
    },
    getForm: function () {
      return o;
    },
  };
})();

KTUtil.onDOMContentLoaded(function () {
  document.querySelector("#kt_modal_create_project") &&
    (KTModalCreateProject.init(),
    KTModalCreateProjectType.init(),
    KTModalCreateProjectBudget.init(),
    KTModalCreateProjectSettings.init(),
    KTModalCreateProjectTeam.init(),
    KTModalCreateProjectTargets.init(),
    KTModalCreateProjectFiles.init(),
    KTModalCreateProjectComplete.init());
})

export { KTModalCreateProject as KTModalCreateProject }

// "undefined" != typeof module &&
  //   void 0 !== module.exports &&
  //   (window.KTModalCreateProject = module.exports = KTModalCreateProject);

// // Declare KTModalCreateProjectType for Webpack support
// if (typeof module !== 'undefined' && typeof module.exports !== 'undefined') {
//   module.exports = KTModalCreateProject;
// } 

// export default KTModalCreateProject;
