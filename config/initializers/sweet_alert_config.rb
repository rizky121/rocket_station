# frozen_string_literal: true

Rails.application.configure do
  config.swal_config = {
    submit_button: {
      button_class: 'btn btn-primary',
      confirm_message_class: 'sa-confirm',
      icon_path: 'icons/duotone/general/gen037.svg',
      id: nil,
      path: 'javascript:void(0);',
      data: {
        cancel_button_text: 'Cancel',
        confirm_button_text: 'Yes, Submit!',
        id: '',
        no_confirm: nil,
        no_success_alert: nil,
        redirect_path: nil,
        send_method: nil,
        success_title: 'Successfully Saved!',
        success_message: '',
        warning_title: 'Are you sure?',
        warning_message: "You won't be able to revert this!"
      }
    },
    delete_button: {
      button_class: 'btn btn-white mb-1',
      confirm_message_class: 'sa-confirm',
      icon_path: 'icons/duotone/general/gen027.svg',
      id: nil,
      label: 'Delete',
      path: 'javascript:void(0);',
      data: {
        cancel_button_text: 'Cancel',
        confirm_button_text: 'Yes, Delete!',
        id: '',
        no_confirm: nil,
        no_success_alert: nil,
        redirect_path: nil,
        send_method: :delete,
        success_title: 'Deleted successfully',
        success_message: '',
        error_title: 'Deleted failed',
        error_message: '',
        warning_title: 'Are you sure?',
        warning_message: "You won't be able to revert this!"
      }
    }
  }
end
