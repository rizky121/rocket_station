import Quill from 'quill';
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    taskUrl: String
  }
  static targets = [
    "name", "description", "priority", "point", "labels", "tags", "listId", "status",
    "assignmentRole", "assignmentUserId"
  ]

  connect() {
    this.initQuillEditorChanges()
    this.initSelect2Changes()
  }

  updateTask() {
    let taskUrl = this.taskUrlValue;
    let csrfToken = $('meta[name="csrf-token"]').attr('content');
    // console.log('this.taskParams', this.taskParams());

    $.ajax(
      {
        beforeSend: function(xhr) {
          xhr.setRequestHeader('X-CSRF-Token', csrfToken)
        },
        url: taskUrl,
        method: 'put',
        dataType: 'script',
        data: {
          task: this.taskParams()
        },
      }
    )
  }

  taskParams() {
    let data = {}

    if (this.hasNameTarget) {
      data['name'] = this.nameTarget.value;
    }

    if (this.hasPriorityTarget) {
      data['priority'] = this.priorityTarget.value;
    }

    if (this.hasPointTarget) {
      data['point'] = this.pointTarget.value;
    }

    if (this.hasLabelsTarget) {
      data['labels'] = this.labelsTarget.value;
    }

    if (this.hasTagsTarget) {
      data['tags'] = this.tagsTarget.value;
    }

    if (this.hasListIdTarget) {
      data['list_id'] = this.listIdTarget.value;
    }

    if (this.hasStatusTarget) {
      data['status'] = this.statusTarget.value;
    }

    if (this.hasDescriptionTarget) {
      data['description'] = this.descriptionTarget.value;
    }

    if (this.hasAssignmentRoleTarget || this.hasAssignmentUserIdTarget) {
      data['assignments_attributes'] = {}

      if (this.hasAssignmentUserIdTarget) {
        data['assignments_attributes']['user_ids'] = $(`#${this.assignmentUserIdTarget.id}`).val();
      }

      if (this.hasAssignmentRoleTarget) {
        data['assignments_attributes']['role'] = $(`#${this.assignmentRoleTarget.id}`).val();
      }
    }

    return this.removeEmpty(data)
  }

  removeEmpty(obj) {
    for (var propName in obj) {
      if (obj[propName] === null || obj[propName] === undefined || obj[propName] === "") {
        delete obj[propName];
      }
    }
    return obj
  }

  initSelect2Changes() {
    $.each($('.form-select'), function(_idx, elm) {
      $(elm).on('select2:select select2:unselect', function() {
        let event = new Event('change', { bubbles: true })
        this.dispatchEvent(event);
      })
    })
  }

  initQuillEditorChanges() {
    if (this.hasDescriptionTarget) {
      let elm = document.getElementById(this.descriptionTarget.id);
      let it = this;
  
      setTimeout(function() {
        let quill = Quill.find(elm);
  
        quill.on('text-change', function(delta, oldDelta, source) {
          it.updateTask();
        });
      }, 200)
    }
  }
}
