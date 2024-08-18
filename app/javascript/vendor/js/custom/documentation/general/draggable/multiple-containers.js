"use strict";

import KTUtil from 'vendor/js/plugins/global/util';
import { Sortable, MultiDrag } from 'sortablejs';

Sortable.mount(new MultiDrag());

var KTDraggableMultiple = {
  init: function () {
    !(function () {
      var el = document.querySelectorAll(".draggable-zone");
      if (0 === el.length) return !1;``

      for (var i = 0; i < el.length; i++) {
        new Sortable.create(el[i], {
          group: 'shared',
          forceFallback: true,
          multiDrag: true,
          draggable: ".draggable",
          handle: ".draggable .draggable-handle",
          animation: 150,
          scrollSensitivity: 100,
          mirror: { appendTo: "body", constrainDimensions: !0 },
          onEnd: function (evt) {
            var itemEl = evt.item;  // dragged HTMLElement
            var csrfToken = $('meta[name="csrf-token"]').attr('content');
            var draggableAction = $(itemEl).data('action');

            switch(draggableAction) {
              case 'table-board-move-task':
                tableBoardMoveTask(evt, itemEl, csrfToken);

                break;
              default:
                return
            }
          },
        });
      }
    })();
  },
};

function tableBoardMoveTask(evt, itemEl, csrfToken) {
  var board = $(itemEl).parent(),          // Statuses
      listId = board.data('list-id'),      // list
      status = board.data('task-status'),  // Status
      position = evt.newIndex,             // position
      moveTaskLink = $(itemEl).data("move-task-link"),
      params;

    params = `task[list_id]=${listId}`
    params += `&task[status]=${status}`
    params += `&task[position]=${position}`

  $.ajax({
    beforeSend: function(xhr) {
      xhr.setRequestHeader('X-CSRF-Token', csrfToken)
    },
    url: `${moveTaskLink}?${params}`,
    dataType: "json",
    method: "put"
  });
}

KTUtil.onDOMContentLoaded(function () {
  KTDraggableMultiple.init();
});

export default KTDraggableMultiple;

// https://github.com/SortableJS/Sortable
