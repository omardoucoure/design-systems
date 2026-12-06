(function () {
  function report() {
    var stage = document.querySelector(".at-stage");
    if (!stage || !window.webkit || !webkit.messageHandlers.atlasSize) return;
    var r = stage.getBoundingClientRect(), m = parseFloat(getComputedStyle(stage).marginLeft) || 0;
    webkit.messageHandlers.atlasSize.postMessage({ width: Math.ceil(r.width + m * 2), height: Math.ceil(r.height + m * 2) });
  }
  function watch() {
    var stage = document.querySelector(".at-stage");
    if (!stage) return setTimeout(watch, 50);
    new ResizeObserver(report).observe(stage);
    report();
  }
  watch();
})();
