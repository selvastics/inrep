(function() {
  var done = false;
  function toTop() {
    if (done) return;
    done = true;
    $(document).off('shiny:value.inrepScroll');
    try {
      window.scrollTo(0, 0);
    } catch(e) {}
    if (document.documentElement) document.documentElement.scrollTop = 0;
    if (document.body) document.body.scrollTop = 0;
  }
  $(document).off('shiny:value.inrepScroll');
  $(document).on('shiny:value.inrepScroll', function(event) {
    if (event.name === 'page_content' || event.name === 'study_ui') {
      // Scroll as soon as the new content is in the DOM, before it is painted
      if (window.MutationObserver && event.target) {
        var obs = new MutationObserver(function() { obs.disconnect(); toTop(); });
        obs.observe(event.target, { childList: true, subtree: true });
      }
      setTimeout(toTop, 300);
    }
  });
  // No new page was rendered
  setTimeout(toTop, 1500);
})();
