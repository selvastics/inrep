// Events for the log file of a participant (log_data = TRUE): changed inputs,
// button clicks, leaving and returning to the browser tab, and the number of
// mouse movements. Read by launch_study() as input$inrep_log.
$(document).ready(function() {
  var count = 0, moves = 0;

  function send(event, element, value) {
    count++;
    Shiny.setInputValue('inrep_log', {
      count: count,
      event: event,
      element: element || null,
      value: value === undefined ? null : value
    }, {priority: 'event'});
  }

  $(document).on('change', 'input, select, textarea', function() {
    if (this.type === 'checkbox' || this.type === 'radio') {
      // One name for all options of a question; a single checkbox has the value "on"
      send(this.checked ? 'input' : 'input_cleared', this.name || this.id, this.value === 'on' ? null : this.value);
    } else {
      send('input', this.id || this.name, $(this).val());
    }
  });

  // In the capture phase, so that a click on "Next" is logged before the page changes
  document.addEventListener('click', function(event) {
    var button = $(event.target).closest('button, .btn, input[type="button"], input[type="submit"]')[0];
    if (button) send('click', button.id || $(button).text().trim());
  }, true);

  document.addEventListener('visibilitychange', function() {
    send(document.hidden ? 'tab_left' : 'tab_returned');
  });

  $(document).on('mousemove', function() {
    moves++;
    if (moves % 100 === 0) send('mouse', null, moves);
  });
});
