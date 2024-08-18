document.addEventListener('turbo:load', function() {
  $('body').on('click', '.remove-new-event-image', function(e){
    $('#event-image-' + $(this).data('id')).remove();
    $('.field-image-' + $(this).data('id')).remove();
  });

  $('body').on('click', '.remove-new-event-file', function(e){
    $('#event-file-' + $(this).data('id')).remove();
    $('.field-file-' + $(this).data('id')).remove();
  });

  $('body').on('click', '.delete-event-gallery', function(e){
    var delete_url = $(this).data('url');
    Swal.fire({
      title: "Are you sure?",
      text: "You won't be able to revert this!",
      icon: "warning",
      buttonsStyling: false,
      showCancelButton: true,
      confirmButtonText: 'Yes, Delete!',
      cancelButtonText: 'Cancel',
      customClass: {
          cancelButton: 'btn btn-active-light-primary',
          confirmButton: 'btn btn-danger'
      }
    }).then((result) => {
      if (result.isConfirmed) {
        $.ajax({
          beforeSend: function(xhr) {xhr.setRequestHeader('X-CSRF-Token', $('meta[name="csrf-token"]').attr('content'))},
          type: "DELETE",
          dataType: "script",
          url: delete_url,
        })
      }
    });
  })
})