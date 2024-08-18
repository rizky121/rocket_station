import Core from '@uppy/core'
import FileInput from '@uppy/file-input'
import Informer from '@uppy/informer'
import ProgressBar from '@uppy/progress-bar'
import ThumbnailGenerator from '@uppy/thumbnail-generator'

function fileUpload(fileInput) {
  const hiddenInput = document.querySelector('.upload-data'),
        imagePreview = document.querySelector('.upload-preview'),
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

  uppy.on('thumbnail:generated', (file, preview) => {
    var event_image = $('.event-image').length

    if (event_image == 10) {
      uppy.info('Maximum upload 10 images', 'error', 3000)
    }else{
      var id = new Date().getTime();

      var image_field = document.createElement("input");
      image_field.setAttribute("type", "file");
      image_field.setAttribute("class", `d-none event-image field-image-${id}`);
      image_field.setAttribute("name", `images[]`);

      const dataTransfer = new DataTransfer();
      dataTransfer.items.add(file['data']);
      image_field.files = dataTransfer.files;
      $( ".upload-preview" ).append( image_field );

      var image_template = document.querySelector(".image-template");
      var clone_image_template = image_template.cloneNode(true)
      clone_image_template.querySelector(".image-input-wrapper").style.backgroundImage = `url(${preview})`;
      clone_image_template.querySelector(".remove-new-event-image").setAttribute( 'data-id', id );
      clone_image_template.setAttribute( 'id', `event-image-${id}` );
      clone_image_template.classList.remove('d-none')
      document.querySelector(".upload-preview").appendChild(clone_image_template);
    } 
  });
}

export default fileUpload
