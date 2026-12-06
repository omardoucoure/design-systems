(function () {
  function report() {
    var stage = document.querySelector(".at-stage");
    if (!stage || !window.webkit || !webkit.messageHandlers.atlasSize) return;
    var r = stage.getBoundingClientRect(), m = parseFloat(getComputedStyle(stage).marginBottom) || 0;
    webkit.messageHandlers.atlasSize.postMessage({ height: Math.ceil(r.bottom + window.scrollY + m) });
  }
  function watch() {
    var stage = document.querySelector(".at-stage");
    if (!stage) return setTimeout(watch, 50);
    new ResizeObserver(report).observe(stage);
    report();
  }
  watch();
})();
