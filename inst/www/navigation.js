function forceScrollToTop() {
  try {
    window.scrollTo(0, 0);
  } catch(e) {
    try {
      document.documentElement.scrollTop = 0;
      document.body.scrollTop = 0;
    } catch(e2) {
      // Ignore errors
    }
  }
}

// Execute scroll on page load
document.addEventListener('DOMContentLoaded', forceScrollToTop);

// Not for other outputs: the message about missing answers appears
// next to the buttons, where the participant is
$(document).on('shiny:value', function(event) {
  if (event.name === 'page_content' || event.name === 'study_ui') {
    setTimeout(forceScrollToTop, 10);
  }
});

// Click guard for Next, Back and Submit. One click is taken; further
// clicks are dropped until the next page has arrived (or the server
// reports that the page stays, e.g. after a validation error). On a
// new page the buttons work only after 0.7 s without clicks, so a
// run of fast clicks moves one page; at the latest 2 s after a page
// has arrived the next click is taken again, so a person who keeps
// clicking is not locked out. Each
// click also sends the page it was made on, so the server can
// ignore a click from a page that has already been left.
if (!window.inrepNavGuard) {
  window.inrepNavGuard = true;
  var navQuietMs = 700;
  var navMaxWaitMs = 2000;
  var navBusy = false, navTimer = null, navSeq = 0, navReadyAt = 0, navArrivedAt = 0;
  var navSelector = '#next_page, #prev_page, #submit_study';
  function navRelease() {
    navBusy = false;
    if (navTimer) { clearTimeout(navTimer); navTimer = null; }
    // Study scripts can listen to this, e.g. to show a page again
    // that they hid while waiting for the server
    document.dispatchEvent(new Event('inrep:navrelease'));
  }
  document.addEventListener('click', function(e) {
    var btn = e.target && e.target.closest ? e.target.closest(navSelector) : null;
    if (!btn) return;
    var now = Date.now();
    if (navBusy || now < navReadyAt) {
      navReadyAt = Math.max(navReadyAt, Math.min(now + navQuietMs, navArrivedAt + navMaxWaitMs));
      e.stopImmediatePropagation();
      e.preventDefault();
      return;
    }
    navBusy = true;
    btn.inrepNavReached = false;
    // Fallback in case no answer comes back from the server
    navTimer = setTimeout(navRelease, 10000);
    var marker = document.getElementById('inrep-nav-page');
    var page = marker ? parseInt(marker.getAttribute('data-page'), 10) : null;
    navSeq += 1;
    if (window.Shiny && Shiny.setInputValue) {
      Shiny.setInputValue('inrep_nav_token', {page: page, seq: navSeq}, {priority: 'event'});
    }
    // A study script may stop the click before it reaches Shiny
    // (e.g. its own check of missing answers); then nothing is sent
    // and the button is free again at once.
    setTimeout(function() { if (!btn.inrepNavReached) navRelease(); }, 0);
  }, true);
  document.addEventListener('click', function(e) {
    var btn = e.target && e.target.closest ? e.target.closest(navSelector) : null;
    if (btn) btn.inrepNavReached = true;
  }, false);
  $(document).on('shiny:value', function(event) {
    if (event.name === 'page_content' || event.name === 'study_ui') {
      navArrivedAt = Date.now();
      navReadyAt = navArrivedAt + navQuietMs;
      navRelease();
    }
  });
  Shiny.addCustomMessageHandler('inrep_nav_release', function(message) { navRelease(); });
}
