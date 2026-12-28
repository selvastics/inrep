$(document).ready(function() {
  // Track input changes
  $(document).on('change input', 'input, select, textarea', function() {
    Shiny.setInputValue('log_input_change', {
      element_id: $(this).attr('id'),
      element_type: this.tagName.toLowerCase(),
      timestamp: new Date().toISOString(),
      value: $(this).val()
    }, {priority: 'event'});
  });

  // Track button clicks
  $(document).on('click', 'button, .btn, input[type="button"], input[type="submit"]', function() {
    Shiny.setInputValue('log_button_click', {
      element_id: $(this).attr('id'),
      element_text: $(this).text().trim(),
      timestamp: new Date().toISOString()
    }, {priority: 'event'});
  });

  // Track page visibility changes (tab switching)
  document.addEventListener('visibilitychange', function() {
    Shiny.setInputValue('log_visibility_change', {
      hidden: document.hidden,
      timestamp: new Date().toISOString()
    }, {priority: 'event'});
  });

  // Track mouse movements (throttled)
  var mouseMoveCount = 0;
  $(document).on('mousemove', function() {
    mouseMoveCount++;
    if (mouseMoveCount % 100 === 0) { // Log every 100 mouse movements
      Shiny.setInputValue('log_mouse_activity', {
        count: mouseMoveCount,
        timestamp: new Date().toISOString()
      }, {priority: 'event'});
    }
  });
});
