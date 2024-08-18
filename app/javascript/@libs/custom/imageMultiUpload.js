import Core from '@uppy/core'
import FileInput from '@uppy/file-input'
import Informer from '@uppy/informer'
import ProgressBar from '@uppy/progress-bar'
import ThumbnailGenerator from '@uppy/thumbnail-generator'
import XHRUpload from '@uppy/xhr-upload'

function fileUpload(fileInput) {
  const hiddenInput = document.querySelector('.upload-data'),
        imagePreview = document.querySelector('.upload-preview'),
        form = $(fileInput).parents('form'),
        submitButton = document.getElementById('button-form-uppy'),
        formGroup = fileInput.parentNode;

  var image_url = `${window.location.origin}${$('#image_url').data('url')}`;

  var authenticity_token = $('meta[name="csrf-token"]').attr('content');
  var compiledToken, compiledLink;

  if (image_url.includes('?')) {
    compiledToken = `&authenticity_token=${authenticity_token}`
  } else {
    compiledToken = `?authenticity_token=${authenticity_token}`
  }

  compiledLink = `${image_url}${compiledToken}`;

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
    .use(XHRUpload, {
      endpoint: compiledLink,
      fieldName: 'images[]',
    })

  uppy.on('upload-success', (file, response) => {
    $('.upload-preview').append(response.body.images_previews);
    $('.image-blank').remove();
  });

  uppy.on('upload-error', (file, error, response) => {
    submitButton.removeAttribute("disabled")
    submitButton.innerHTML = "Save"
  })
}

export default fileUpload
