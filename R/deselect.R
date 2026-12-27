#' JavaScript that lets participants take back a single-choice answer
#'
#' Used by \code{launch_study()} when \code{config$allow_deselect} is
#' \code{TRUE}. A click on the option that is already selected clears the
#' question. The second click of a double click (within 0.5 s of selecting)
#' keeps the answer, so a habitual double click does not take it back.
#' Keyboard navigation is unchanged. The script installs itself
#' once per page, so studies that bring their own copy do not toggle twice.
#'
#' @return A character string with the script.
#' @keywords internal
#' @noRd
inrep_deselect_js <- function() {
  "
  (function() {
    if (window.inrepDeselectInstalled) return;
    window.inrepDeselectInstalled = true;
    var groups = '.shiny-input-radiogroup, .radioGroupButtons';

    function radioOf(target) {
      if (!target || !target.closest) return null;
      if (target.matches('input[type=radio]')) return target;
      var holder = target.closest('label, .btn');
      if (!holder) return null;
      var r = holder.querySelector('input[type=radio]');
      if (!r && holder.htmlFor) r = document.getElementById(holder.htmlFor);
      return r;
    }

    // Remember whether the option was selected before the click changes it
    function remember(e) {
      var r = radioOf(e.target);
      if (r && r.closest(groups)) r.setAttribute('data-inrep-was', r.checked ? '1' : '0');
    }
    document.addEventListener('mousedown', remember, true);
    document.addEventListener('touchstart', remember, {capture: true, passive: true});

    document.addEventListener('click', function(e) {
      var r = e.target;
      if (!r || !r.matches || !r.matches('input[type=radio]')) return;
      var was = r.getAttribute('data-inrep-was');
      r.removeAttribute('data-inrep-was');
      if (!r.closest(groups)) return;
      var now = Date.now();
      if (was !== '1') { r.setAttribute('data-inrep-selected-at', String(now)); return; }
      var selectedAt = parseInt(r.getAttribute('data-inrep-selected-at') || '0', 10);
      if (now - selectedAt < 500) return;
      setTimeout(function() {
        r.checked = false;
        var holder = r.closest('label, .btn');
        if (holder) holder.classList.remove('active');
        if (window.jQuery) window.jQuery(r).trigger('change');
        else r.dispatchEvent(new Event('change', {bubbles: true}));
      }, 0);
    }, true);
  })();
  "
}
