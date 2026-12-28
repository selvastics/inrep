// Hotkeys for testing a study (debug_mode = TRUE):
//   Ctrl+A  fill the current page
//   Ctrl+Q  fill and go on until the results
//   Ctrl+Y  the same with shorter waiting times
// Fields that already have an answer keep it.
(function() {
  'use strict';
  if (window.inrepDebug) return;
  window.inrepDebug = true;

  var running = false;

  function log(text) { console.log('[inrep debug] ' + text); }
  function visible(el) { return el.offsetParent !== null && !el.disabled; }
  function pick(list) { return list[Math.floor(Math.random() * list.length)]; }
  function all(selector) { return Array.from(document.querySelectorAll(selector)); }
  function changed(el) {
    el.dispatchEvent(new Event('input', { bubbles: true }));
    $(el).trigger('change');
  }

  function fillPage() {
    all('select').forEach(function(select) {
      var box = select.selectize ? select.selectize.$wrapper[0] : select;
      if (!visible(box) || select.value) return;
      var values = select.selectize ? Object.keys(select.selectize.options) :
        Array.from(select.options).map(function(o) { return o.value; });
      values = values.filter(function(v) { return v !== '' && v !== 'other'; });
      if (values.length === 0) return;
      if (select.selectize) select.selectize.setValue(pick(values));
      else { select.value = pick(values); changed(select); }
    });

    all('input[type="number"]').forEach(function(input) {
      if (!visible(input) || input.value !== '') return;
      var min = input.min === '' ? 18 : Math.max(18, +input.min);
      var max = input.max === '' ? 75 : Math.min(75, +input.max);
      if (min > max) min = max = +(input.max || input.min);
      input.value = min + Math.floor(Math.random() * (max - min + 1));
      changed(input);
    });

    all('input[type="text"], textarea').forEach(function(input) {
      if (!visible(input) || input.readOnly || input.value !== '') return;
      if (!input.id || $(input).closest('.selectize-control').length) return;
      input.value = 'Test ' + (100 + Math.floor(Math.random() * 900));
      changed(input);
    });

    // One tick per group of checkboxes, and every checkbox that stands alone
    var groups = {};
    all('input[type="checkbox"], input[type="radio"]').forEach(function(input) {
      if (!visible(input)) return;
      var name = input.name || input.id;
      (groups[name] = groups[name] || []).push(input);
    });
    Object.keys(groups).forEach(function(name) {
      var group = groups[name];
      if (group.some(function(input) { return input.checked; })) return;
      var options = group.filter(function(input) { return input.value !== 'other'; });
      pick(options.length ? options : group).click();
    });

    all('.inrep-vas--untouched input[type="range"]').forEach(function(range) {
      range.value = Math.round(+range.min + Math.random() * (range.max - range.min));
      changed(range);
    });
  }

  function onResults() {
    return $('.results-container, #report-content').length > 0;
  }

  function nextButton() {
    var ids = ['next_page', 'submit_study', 'begin_test', 'start_test', 'submit_response'];
    var button = ids.map(function(id) { return document.getElementById(id); })
      .filter(function(el) { return el && visible(el); })[0];
    // Pages with their own button
    return button || all('#page_content button').filter(function(el) {
      return visible(el) && /next|weiter|start|begin|continue|submit|suivant|siguiente|continuar/i.test(el.textContent);
    })[0];
  }

  // Next, Submit and so on until the results. Stops when a page stays after
  // five attempts, for example because of a validation function.
  function runStudy(pause) {
    var attempts = 0, page = null;
    running = true;

    function stop(reason) { running = false; log(reason); }

    function step() {
      if (!running) return;
      if (onResults()) return stop('results reached');
      var content = $('#page_content').text();
      attempts = content === page ? attempts + 1 : 0;
      page = content;
      if (attempts === 5) return stop('stopped, the page does not change');

      fillPage();
      setTimeout(function() {
        fillPage(); // fields that appeared after the first answers
        setTimeout(function() {
          var button = nextButton();
          if (button) button.click(); // none yet on a page with a waiting time
          setTimeout(step, pause);
        }, pause / 4);
      }, pause / 2);
    }
    step();
  }

  document.addEventListener('keydown', function(event) {
    if (!(event.ctrlKey || event.metaKey) || event.repeat) return;
    var key = event.key.toLowerCase();
    if (!['a', 'q', 'y'].includes(key)) return;
    event.preventDefault();
    if (key === 'a') {
      fillPage();
      setTimeout(fillPage, 500);
    } else if (!running) {
      runStudy(key === 'q' ? 2000 : 1000);
    }
  }, true);

  log('Ctrl+A fills the page, Ctrl+Q runs the study, Ctrl+Y runs it faster');
})();
