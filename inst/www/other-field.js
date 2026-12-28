// Shows the text field of a question (allow_other_text) while the option
// "other" is selected, for dropdowns, radio buttons and checkboxes.
function inrepOtherField(inputId, containerId) {
  var event = 'change.inrepOther' + inputId.replace(/\W/g, '_');

  function update() {
    var field = document.getElementById(inputId);
    var container = $(document.getElementById(containerId)).stop(true, true);
    var selected = field && ($(field).val() === 'other' ||
      $(field).find('input[value="other"]').is(':checked'));
    if (selected) container.slideDown(150); else container.slideUp(150);
  }

  $(document).off(event).on(event, function(e) {
    var field = document.getElementById(inputId);
    if (field && (field === e.target || $.contains(field, e.target))) update();
  });
}
