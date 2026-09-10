// app/javascript/controllers/dropzone_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "preview", "container"]
  static values = {
    maxFiles: { type: Number, default: 1 },
    maxFileSize: { type: Number, default: 10 },
    acceptedFiles: { type: String, default: "image/jpeg,image/png,image/jpg,application/pdf" },
    dictDefaultMessage: { type: String, default: "Drop receipt/documents here or click to browse" }
  }

  connect() {
    this.attempts = 0
    this.initDropzone()
  }

  disconnect() {
    if (this.dropzone && typeof this.dropzone.destroy === 'function') {
      this.dropzone.destroy()
    }
  }

  initDropzone() {
    const DropzoneClass = window.Dropzone
    if (!DropzoneClass) {
      if (this.attempts < 30) {
        this.attempts++
        setTimeout(() => this.initDropzone(), 100)
      }
      return
    }

    if (this.element.dropzone) {
      return
    }

    DropzoneClass.autoDiscover = false

    const form = this.element.closest('form')
    const options = {
      url: form ? (form.action || '#') : '#',
      autoProcessQueue: false,
      maxFiles: this.maxFilesValue,
      maxFilesize: this.maxFileSizeValue,
      acceptedFiles: this.acceptedFilesValue,
      dictDefaultMessage: this.dictDefaultMessageValue,
      addRemoveLinks: true,
      dictRemoveFile: "Remove",
      createImageThumbnails: true,
      thumbnailWidth: 80,
      thumbnailHeight: 80
    }

    this.dropzone = new DropzoneClass(this.element, options)

    this.dropzone.on("addedfile", (file) => {
      if (this.maxFilesValue === 1 && this.dropzone.files.length > 1) {
        this.dropzone.removeFile(this.dropzone.files[0])
      }

      if (this.hasInputTarget) {
        try {
          const dataTransfer = new DataTransfer()
          dataTransfer.items.add(file)
          this.inputTarget.files = dataTransfer.files
          this.inputTarget.dispatchEvent(new Event('change', { bubbles: true }))
        } catch (e) {
          console.log("DataTransfer sync:", e)
        }
      }
    })

    this.dropzone.on("removedfile", (file) => {
      if (this.hasInputTarget) {
        this.inputTarget.value = ""
        this.inputTarget.dispatchEvent(new Event('change', { bubbles: true }))
      }
    })
  }
}
