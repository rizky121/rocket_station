document.addEventListener('turbo:load', function() {
  document.querySelectorAll('.remove-image').forEach( function(elm, id) {
    elm.addEventListener('click', function(){
      var imageCol = document.querySelector(elm.getAttribute('data-pic-id'))
      imageCol.hidden = true;
      var destroyField = imageCol.querySelector('.destroy-field')
      destroyField.value = true
      destroyField.setAttribute('value', true)
    })
  })

  document.querySelectorAll('.poster-image').forEach( function(elm, id) {
    elm.addEventListener('click', function(){
      var els = document.getElementsByClassName("is_poster");
      Array.prototype.forEach.call(els, function(el) {
          el.value = false;
      });

      var els = document.getElementsByClassName("poster-image");
      Array.prototype.forEach.call(els, function(el) {
          el.classList.remove('btn-success');
      });

      elm.classList.add("btn-success");
      var imageCol = document.querySelector(elm.getAttribute('data-pic-id'))
      var destroyField = imageCol.querySelector('.is_poster')
      destroyField.value = true;
      destroyField.setAttribute('value', true)
    })
  })
})