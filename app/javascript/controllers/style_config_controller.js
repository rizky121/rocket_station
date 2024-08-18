import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    var activeSectionName = this.activeSectionName;
    var activeActionName  = this.activeActionName;
    var menuItems = $('.menu-item-section');
    var it = this

    $.each(menuItems, function(_i, menuItem) {
      var sectionNames = it.getDataAttribute(menuItem, 'section-name');
      var actionNames = it.getDataAttribute(menuItem, 'action-name');

      if (sectionNames.includes(activeSectionName) && actionNames.includes(activeActionName)) {
        it.setActiveSection(menuItem);
      }

      if (sectionNames.includes(activeSectionName) && actionNames.toString() == '') {
        it.setActiveSection(menuItem);
      }
    });
  }

  get activeSectionName() {
    return this.data.get('activeSectionName');
  }

  get activeActionName() {
    return this.data.get('activeActionName');
  }

  getDataAttribute(menuItem, attributeName) {
    var data = $(menuItem).data(attributeName);

    if (data == undefined || data == '') {
      return [];
    } else {
      return data.split(',');
    }
  }

  setActiveSection(menuItem) {
    var isSubMenu = $(menuItem).data('sub-menu');
    var menuItemLink = $(menuItem).children();
    var svgIcon = $(menuItem).find('.svg-icon')[0];

    $(menuItemLink).addClass('active');
    this.changeIconState(svgIcon);

    if (isSubMenu) {
      var parentMenu = $(menuItem).parent().parent();
      var parentMenuIcon = $(parentMenu).find('.svg-icon')[0];

      this.activateMenu(parentMenu, parentMenuIcon)

      if ($(parentMenu).data('sub-menu')) {
        var grandParentMenu = $(parentMenu).parent().parent();
        var grandParentMenuIcon = $(grandParentMenu).find('.svg-icon')[0];

        this.activateMenu(grandParentMenu, grandParentMenuIcon)
      }
    }
  }

  activateMenu(menu, menuIcon) {
    $(menu).addClass('show');
    this.changeIconState(menuIcon);
  }

  changeIconState(iconItem) {
    $(iconItem).removeClass('config-item-icon');
    $(iconItem).addClass('config-item-icon-active');
  }
}