// app/javascript/controllers/quill_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["editor", "input"]
  static values = {
    placeholder: String,
    theme: { type: String, default: "snow" }
  }

  connect() {
    this.attempts = 0
    this.initQuill()
  }

  initQuill() {
    const QuillClass = window.Quill
    if (!QuillClass) {
      if (this.attempts < 30) {
        this.attempts++
        setTimeout(() => this.initQuill(), 100)
      }
      return
    }

    const editorEl = this.hasEditorTarget ? this.editorTarget : this.element
    if (editorEl.querySelector('.ql-editor')) {
      return
    }

    const options = {
      theme: this.themeValue || 'snow',
      placeholder: this.hasPlaceholderValue ? this.placeholderValue : 'Type description or notes...',
      modules: {
        toolbar: [
          [{ header: [1, 2, 3, false] }],
          ['bold', 'italic', 'underline', 'strike'],
          [{ list: 'ordered' }, { list: 'bullet' }],
          ['link', 'clean']
        ]
      }
    }

    this.quill = new QuillClass(editorEl, options)

    if (this.hasInputTarget && this.inputTarget.value) {
      this.quill.root.innerHTML = this.inputTarget.value
    }

    this.quill.on('text-change', () => {
      if (this.hasInputTarget) {
        const html = this.quill.root.innerHTML === '<p><br></p>' ? '' : this.quill.root.innerHTML
        this.inputTarget.value = html
        this.inputTarget.dispatchEvent(new Event('input', { bubbles: true }))
      }
    })
  }
}
