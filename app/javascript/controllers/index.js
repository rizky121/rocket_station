// app/javascript/controllers/index.js
// Import and register all your controllers from the importmap under controllers/*

import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"

// FinTrack Core Component Controllers
import Select2Controller from "controllers/select2_controller"
import FlatpickrController from "controllers/flatpickr_controller"
import QuillController from "controllers/quill_controller"
import DropzoneController from "controllers/dropzone_controller"
import CurrencyInputController from "controllers/currency_input_controller"
import DropdownController from "controllers/dropdown_controller"
import SmartDefaultsController from "controllers/smart_defaults_controller"
import AnchorPreviewController from "controllers/anchor_preview_controller"
import EndowedProgressController from "controllers/endowed_progress_controller"
import SimulatorController from "controllers/simulator_controller"
import DashboardCustomizerController from "controllers/dashboard_customizer_controller"
import CollapsibleController from "controllers/collapsible_controller"

// FinTrack Dedicated Form & List Controllers
import SavingFormController from "controllers/saving_form_controller"
import LoanFormController from "controllers/loan_form_controller"
import InvestmentFormController from "controllers/investment_form_controller"
import PlanningFormController from "controllers/planning_form_controller"
import TaxFormController from "controllers/tax_form_controller"
import InsuranceFormController from "controllers/insurance_form_controller"
import AccountFormController from "controllers/account_form_controller"
import RecordTemplateFormController from "controllers/record_template_form_controller"
import RecordFormController from "controllers/record_form_controller"
import RecordsListController from "controllers/records_list_controller"
import FinanceMaskController from "controllers/finance_mask_controller"

// Register Core Components
application.register("select2", Select2Controller)
application.register("flatpickr", FlatpickrController)
application.register("quill", QuillController)
application.register("dropzone", DropzoneController)
application.register("currency-input", CurrencyInputController)
application.register("dropdown", DropdownController)
application.register("smart-defaults", SmartDefaultsController)
application.register("anchor-preview", AnchorPreviewController)
application.register("endowed-progress", EndowedProgressController)
application.register("simulator", SimulatorController)
application.register("dashboard-customizer", DashboardCustomizerController)
application.register("collapsible", CollapsibleController)
application.register("finance-mask", FinanceMaskController)

// Register Form & List Controllers
application.register("saving-form", SavingFormController)
application.register("loan-form", LoanFormController)
application.register("investment-form", InvestmentFormController)
application.register("planning-form", PlanningFormController)
application.register("tax-form", TaxFormController)
application.register("insurance-form", InsuranceFormController)
application.register("account-form", AccountFormController)
application.register("record-template-form", RecordTemplateFormController)
application.register("record-form", RecordFormController)
application.register("records-list", RecordsListController)

// Eager load all other controllers defined in the import map under controllers/**/*_controller
eagerLoadControllersFrom("controllers", application)
