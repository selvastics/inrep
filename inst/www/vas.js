(function() {
  if (window.__inrepVas) return;
  window.__inrepVas = true;
  // Pointer input is handled here, not by the browser's range input:
  // - iOS Safari only moves a native range by dragging its thumb, so a tap on
  //   the line would do nothing (or answer 50) while the thumb is hidden.
  // - On touch screens a vertical swipe over the slider must scroll the page
  //   without setting an answer.
  // The range input stays in place for keyboard use, screen readers and the value.
  function wrap(el) { return el && el.closest ? el.closest('.inrep-vas') : null; }
  function rangeOf(w) { return w.querySelector('.inrep-vas__range'); }
  function render(w) {
    var r = rangeOf(w), min = +r.min, max = +r.max, v = +r.value;
    var text = v + (w.getAttribute('data-suffix') || '');
    w.style.setProperty('--pos', ((v - min) / (max - min)).toFixed(4));
    w.querySelector('.inrep-vas__value').textContent = text;
    r.setAttribute('aria-valuetext', text);
  }
  function commit(w) {
    w.classList.remove('inrep-vas--untouched');
    render(w);
    var id = w.getAttribute('data-input-id'), v = +rangeOf(w).value;
    if (w.__sent === v) return;
    w.__sent = v;
    if (window.Shiny && Shiny.setInputValue) {
      Shiny.setInputValue(id, v);
      Shiny.setInputValue(id + '_touched', true);
    }
  }
  function setFromX(w, clientX) {
    var r = rangeOf(w), box = r.getBoundingClientRect();
    var thumb = parseFloat(getComputedStyle(w).getPropertyValue('--vas-thumb')) || 28;
    var p = (clientX - box.left - thumb / 2) / Math.max(1, box.width - thumb);
    p = Math.min(1, Math.max(0, p));
    var min = +r.min, max = +r.max, step = +r.step || 1;
    r.value = Math.round((min + p * (max - min)) / step) * step;
    commit(w);
  }
  var drag = null;  // {w, id, x, y, type, active}
  document.addEventListener('pointerdown', function(e) {
    var w = wrap(e.target);
    if (!w || e.button > 0) return;
    var box = rangeOf(w).getBoundingClientRect();
    if (e.clientY < box.top - 8 || e.clientY > box.bottom + 8) return;  // labels, bubble
    drag = { w: w, id: e.pointerId, x: e.clientX, y: e.clientY, type: e.pointerType, active: false };
    rangeOf(w).focus({ preventScroll: true });
    if (e.pointerType === 'mouse') {           // mouse: answer on press, like a normal slider
      drag.active = true;
      try { w.setPointerCapture(e.pointerId); } catch (err) {}
      setFromX(w, e.clientX);
      e.preventDefault();
    }
  }, true);
  document.addEventListener('pointermove', function(e) {
    if (!drag || e.pointerId !== drag.id) return;
    if (!drag.active) {
      var dx = Math.abs(e.clientX - drag.x), dy = Math.abs(e.clientY - drag.y);
      if (dy > 8 && dy > dx) { drag = null; return; }   // vertical swipe: let the page scroll
      if (dx > 6 && dx >= dy) {
        drag.active = true;
        try { drag.w.setPointerCapture(e.pointerId); } catch (err) {}
      }
    }
    if (drag && drag.active) { setFromX(drag.w, e.clientX); e.preventDefault(); }
  }, true);
  document.addEventListener('pointerup', function(e) {
    if (!drag || e.pointerId !== drag.id) return;
    if (!drag.active) setFromX(drag.w, e.clientX);    // a tap sets the value where it lands
    drag = null;
  }, true);
  document.addEventListener('pointercancel', function(e) {
    if (drag && e.pointerId === drag.id) drag = null;  // the browser took over (scrolling)
  }, true);
  // Keyboard (arrows, Page Up/Down, Home/End) changes the range input natively
  document.addEventListener('input', function(e) {
    var w = wrap(e.target);
    if (w && e.target.classList.contains('inrep-vas__range')) commit(w);
  }, true);
  // A value restored from an earlier visit is sent again once Shiny is ready
  function resend() {
    document.querySelectorAll('.inrep-vas[data-initial=set]:not([data-resent])').forEach(function(w) {
      w.setAttribute('data-resent', '1');
      commit(w);
    });
  }
  $(document).on('shiny:connected shiny:value', function() { setTimeout(resend, 0); });
})();
