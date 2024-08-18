"use strict";

var KTJKanbanDemoRich = {
  init: function (boardData) {
    var s;
    s = new jKanban({
      element: "#kt_docs_jkanban_rich",
      gutter: "5px",
      widthBoard: "380px",
      dragItems: true,
      itemAddOptions: {
        enabled: true,
        content: "+",
        class: "kanban-title-button btn btn-xs addToDo",
        footer: false,
      },
      buttonClick: function (_el, boardId) {
        let kanbanBoard = document.getElementById("kt_docs_jkanban_rich");
        let newTaskLink = kanbanBoard.getAttribute("data-new-task-link");
        let listId = kanbanBoard.getAttribute("data-list-id");

        $.ajax({
          url: `${newTaskLink}?task[status]=${boardId.slice(
            1
          )}&task[list_id]=${listId}`,
          dataType: "script",
          method: "get",
        });
      },
      dragBoards: false,
      dropEl: function (el, target, _source, _sibling) {
        var csrf_token = $('meta[name="csrf-token"]').attr("content"),
          board = $(target).parent(), // Statuses
          listId = board.parent().parent().data("list-id"), // list
          status = board.data("id"), // Status
          boardTasks = board.children().find(".kanban-item"), // positions list
          position = Array.from(boardTasks).indexOf(el) + 1, // position
          moveTaskLink = $(el).children().data("move-task-link"),
          params;

        params = `task[list_id]=${listId}`;
        params += `&task[status]=${status.slice(1)}`;
        params += `&task[position]=${position}`;
        params += `&authenticity_token=${csrf_token}`;

        $.ajax({
          url: `${moveTaskLink}?${params}`,
          dataType: "json",
          method: "put",
        });
      },
      dragendBoard: function (el) {
        console.log("el", el);
      },
      boards: boardData,
    });

    $("#kt_docs_jkanban_rich").on(
      "click",
      ".kanban-item .card-header",
      function () {
        var editTaskLink = $(this).closest(".card").data("edit-task-link");
        $.ajax({
          url: editTaskLink,
          dataType: "script",
          method: "get",
        });
      }
    );
  },
};

KTUtil.onDOMContentLoaded(function () {
  var elJKanban = document.getElementById("kt_docs_jkanban_rich");

  if (elJKanban != undefined) {
    var boardData = JSON.parse(elJKanban.getAttribute("data-boards"));
    KTJKanbanDemoRich.init(boardData);
    setTimeout(function () {
      KTMenu.init();
    }, 300);
  }
});

// source: https://github.com/riktar/jkanban
// var kanban = new jKanban({
//   element          : '',                                           // selector of the kanban container
//   gutter           : '15px',                                       // gutter of the board
//   widthBoard       : '250px',                                      // width of the board
//   responsivePercentage: false,                                    // if it is true I use percentage in the width of the boards and it is not necessary gutter and widthBoard
//   dragItems        : true,                                         // if false, all items are not draggable
//   boards           : [],                                           // json of boards
//   dragBoards       : true,                                         // the boards are draggable, if false only item can be dragged
//   itemAddOptions: {
//       enabled: false,                                              // add a button to board for easy item creation
//       content: '+',                                                // text or html content of the board button
//       class: 'kanban-title-button btn btn-default btn-xs',         // default class of the button
//       footer: false                                                // position the button on footer
//   },
//   itemHandleOptions: {
//       enabled             : false,                                 // if board item handle is enabled or not
//       handleClass         : "item_handle",                         // css class for your custom item handle
//       customCssHandler    : "drag_handler",                        // when customHandler is undefined, jKanban will use this property to set main handler class
//       customCssIconHandler: "drag_handler_icon",                   // when customHandler is undefined, jKanban will use this property to set main icon handler class. If you want, you can use font icon libraries here
//       customHandler       : "<span class='item_handle'>+</span> %title% "  // your entirely customized handler. Use %title% to position item title
//                                                                            // any key's value included in item collection can be replaced with %key%
//   },
//   click            : function (el) {},                             // callback when any board's item are clicked
//   context          : function (el, event) {},                      // callback when any board's item are right clicked
//   dragEl           : function (el, source) {},                     // callback when any board's item are dragged
//   dragendEl        : function (el) {},                             // callback when any board's item stop drag
//   dropEl           : function (el, target, source, sibling) {},    // callback when any board's item drop in a board
//   dragBoard        : function (el, source) {},                     // callback when any board dragged
//   dragendBoard     : function (el) {},                             // callback when any board stop drag
//   buttonClick      : function(el, boardId) {},                     // callback when the board's button is clicked
//   propagationHandlers: [],                                         // the specified callback does not cancel the browser event. possible values: "click", "context"
// })
