// Closes the window at the end of a study. window.close() does nothing, and does
// not throw, in a tab that the participant opened through a link; window.closed
// shows whether it worked.
(function() {
  try { window.close(); } catch(e) {}
  setTimeout(function() {
    if (window.closed) return;
    try {
      window.location.href = 'about:blank';
    } catch(e2) {
      try {
        document.body.innerHTML = '<div style="text-align: center; padding: 50px; font-size: 18px;">Session completed. Please close this tab.</div>';
      } catch(e3) {}
    }
  }, 300);
})();
