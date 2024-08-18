import Core from '@uppy/core'
import FileInput from '@uppy/file-input'
import Informer from '@uppy/informer'
import ProgressBar from '@uppy/progress-bar'
import ThumbnailGenerator from '@uppy/thumbnail-generator'

function fileUpload(fileInput) {
  const hiddenInput = document.querySelector('.upload-data'),
        imagePreview = document.querySelector('.file-preview'),
        form = $(fileInput).parents('form'),
        submitButton = document.getElementById('button-form-uppy'),
        formGroup = fileInput.parentNode;

  // remove our file input in favour of Uppy's
  formGroup.removeChild(fileInput)

  const uppy = Core({
      autoProceed: true,
    })
    .use(FileInput, {
      target: formGroup,
    })
    .use(Informer, {
      target: formGroup,
    })
    .use(ProgressBar, {
      target: imagePreview.parentNode,
    })
    .use(ThumbnailGenerator, {
      thumbnailWidth: 600,
    })

  uppy.on('file-added', (file, preview) => {
    var event_file = $('.event-file').length

    if (event_file == 10) {
      uppy.info('Maximum upload 10 files', 'error', 3000)
    } else {
      var id = new Date().getTime();

      var file_field = document.createElement("input");
      file_field.setAttribute("type", "file");
      file_field.setAttribute("class", `d-none event-file field-file-${id}`);
      file_field.setAttribute("name", `files[]`);

      const dataTransfer = new DataTransfer();
      dataTransfer.items.add(file['data']);
      file_field.files = dataTransfer.files;
      $( ".file-preview" ).append( file_field );

      if (file['extension'] == 'docx'){
        var preview = '/assets/doc.svg'
      }
      else if (file['extension'] == 'pdf'){
        var preview = '/assets/pdf.svg'
      }
      else {
        var preview = '/assets/upload.svg'
      }

      var file_template = document.querySelector(".file-template");
      var clone_file_template = file_template.cloneNode(true)
      clone_file_template.querySelector(".image-input-wrapper").style.backgroundImage = `url(${preview})`;
      clone_file_template.querySelector(".remove-new-event-file").setAttribute( 'data-id', id );
      clone_file_template.setAttribute( 'id', `event-file-${id}` );
      clone_file_template.classList.remove('d-none')
      document.querySelector(".file-preview").appendChild(clone_file_template);
    }
  })
}

export default fileUpload
