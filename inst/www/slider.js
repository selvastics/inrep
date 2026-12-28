// ion.rangeSlider (shiny::sliderInput) measures its own width when Shiny binds
// it. inrep binds new page content before it is laid out, so the width is 0 and
// the handle would first appear in the left corner. layout.css keeps the slider
// invisible (its space stays reserved) until it has been measured here.
(function() {
  function settle(tries) {
    var pending = false;
    $('.js-range-slider').each(function() {
      var s = $(this).data('ionRangeSlider');
      if (!s || !s.$cache || !s.$cache.cont) return;
      var $cont = s.$cache.cont;
      if ($cont.hasClass('inrep-irs-ready')) return;
      // The slider stylesheet arrives with the first page that has a
      // slider, a moment after the slider itself: wait until it applies
      // (.irs becomes display: block) and the slider has its real width.
      var styled = $cont.css('display') === 'block';
      var width = s.$cache.rs ? s.$cache.rs.outerWidth() : 0;
      if (styled && width > 0) {
        if (Math.abs((s.coords.w_rs || 0) - width) > 1) s.update({});
        s.$cache.cont.addClass('inrep-irs-ready');
      } else if (tries > 120) {
        $cont.addClass('inrep-irs-ready');
      } else {
        pending = true;
      }
    });
    if (pending) requestAnimationFrame(function() { settle(tries + 1); });
  }
  $(document).on('shiny:bound shiny:value', function() {
    requestAnimationFrame(function() { settle(0); });
  });
})();
