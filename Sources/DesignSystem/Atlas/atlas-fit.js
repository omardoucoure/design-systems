window.AtlasFit = function (C, title, term, NATIVE, after, opts) {
  function rewire() {
    C.rewire();
    if (after) after();
  }
  function reveal(id) {
    var e = document.getElementById(id);
    if (!NATIVE || !e || id === term) return;
    var r = e.getBoundingClientRect(), top = 16, by = r.top < top ? r.top - top : r.bottom > innerHeight - 16 ? r.bottom - innerHeight + 16 : 0;
    if (by) scrollBy({ top: by, behavior: "smooth" });
  }
  if (NATIVE && C.dock) C.dock(function () {
    var t = document.getElementById(term), first = C.board.querySelector(".at-panel:not(.is-bare) .at-card");
    if (!t || !first) return null;
    var b = C.board.getBoundingClientRect(), x = t.getBoundingClientRect().left - b.left, f = first.getBoundingClientRect(), y = f.top - b.top + f.height / 2;
    return { id: term, home: t.closest(".at-panel").id, l: x, r: x + 4, t: y - 20, b: y + 20, cx: x + 2, cy: y };
  });
  var groups = null;
  function pieces(fits, deep) {
    groups = groups || [].slice.call(C.board.querySelectorAll(".at-panel:not(.is-bare)")).map(function (p) { return { p: p, cards: [].slice.call(p.querySelectorAll(".at-card")) }; });
    [].forEach.call(C.board.querySelectorAll(".at-panel.is-cont"), function (x) { x.remove(); });
    var out = [], size = deep * fits;
    groups.forEach(function (g) {
      var box = g.p.querySelector(".at-cards");
      g.cards.forEach(function (c) { box.appendChild(c); });
      out.push(g.p);
      for (var i = size; i < g.cards.length; i += size) {
        var q = document.createElement("div"), into = document.createElement("div");
        q.className = g.p.className + " is-cont"; q.id = g.p.id + "-" + (i / size + 1); into.className = "at-cards"; q.appendChild(into);
        g.cards.slice(i, i + size).forEach(function (c) { into.appendChild(c); });
        out.push(q);
      }
    });
    return out;
  }
  function arrange(rows, cap) {
    if (C.board.querySelector(".at-stack")) return;
    var all = C.board.querySelectorAll(".at-panel:not(.is-bare)");
    if (!all.length) return;
    var first = all[0], cs = getComputedStyle(first), card = first.querySelector(".at-card"), head = first.querySelector(".at-head");
    var pad = parseFloat(cs.paddingLeft), gap = parseFloat(getComputedStyle(first.querySelector(".at-cards")).columnGap) || 0;
    var top = 2 * pad + (head ? head.offsetHeight + parseFloat(cs.rowGap) : 0), cw = card.offsetWidth, ch = card.offsetHeight;
    var space = parseFloat(getComputedStyle(rows.firstElementChild).columnGap) || 0, lead = parseFloat(getComputedStyle(rows).rowGap) || 0, W = rows.clientWidth;
    var fits = Math.max(1, Math.floor((W - 2 * pad + gap) / (cw + gap))), half = Math.max(1, Math.floor(((W - space) / 2 - 2 * pad + gap) / (cw + gap))), order;
    var deep = cap < 0 ? -cap : 2;
    if (cap < 0 && half < 2) cap = 2;
    order = pieces(cap > 0 ? fits : half, deep);
    var n = order.map(function (p) { return p.querySelectorAll(".at-card").length; });
    var wide = function (c) { return c * cw + (c - 1) * gap + 2 * pad; };
    function line(i, j, most) {
      for (var r = 1; r <= most; r++) {
        var cols = n.slice(i, j).map(function (k) { return Math.ceil(k / r); });
        if (cols.reduce(function (s, c) { return s + wide(c); }, 0) + (j - i - 1) * space <= W) return { h: top + r * ch + (r - 1) * gap + lead, cols: cols };
      }
      if (j - i > 1) return null;
      var rr = Math.ceil(n[i] / fits);
      return { h: top + rr * ch + (rr - 1) * gap + lead, cols: [Math.ceil(n[i] / rr)] };
    }
    var lines = cap > 0 ? solve() : pairs();
    function solve() {
      var best = [{ h: 0 }], out = [];
      for (var j = 1; j <= order.length; j++) for (var i = 0; i < j; i++) {
        var L = line(i, j, cap); if (!L || !best[i]) continue;
        if (!best[j] || best[i].h + L.h < best[j].h - 0.5) best[j] = { h: best[i].h + L.h, from: i, cols: L.cols };
      }
      for (var at = order.length; at > 0; at = best[at].from) out.unshift({ from: best[at].from, to: at, cols: best[at].cols });
      return out;
    }
    function pairs() {
      var out = [];
      for (var i = 0; i < order.length; i += 2) {
        var j = Math.min(order.length, i + 2), L = line(i, j, deep) || line(i, i + 1, deep);
        out.push({ from: i, to: i + L.cols.length, cols: L.cols });
        if (L.cols.length < j - i) i -= 1;
      }
      return out;
    }
    [].slice.call(rows.children, 1).forEach(function (r) { r.remove(); });
    lines.forEach(function (l) {
      var r = document.createElement("div"); r.className = "at-row"; rows.appendChild(r);
      order.slice(l.from, l.to).forEach(function (p, k) { p.dataset.dir = "grid"; p.style.setProperty("--cols", l.cols[k]); r.appendChild(p); });
    });
  }
  function fit() {
    if (!NATIVE) return;
    var root = document.documentElement, rows = C.board.querySelector(".at-rows"), m = 16, side = rows.firstElementChild;
    root.style.removeProperty("--at-row-space"); root.style.removeProperty("--at-bare-space");
    root.style.setProperty("--at-foot", title.offsetHeight + "px");
    C.stage.style.cssText = "margin: 0 " + (side.offsetWidth + m) + "px " + m + "px " + m + "px;"; C.scale(1);
    var pick = null;
    [-3, -2, 2, 3, 1].some(function (cap) { arrange(rows, cap); rewire(); var f = C.failed().length; if (!pick || f < pick.f) pick = { cap: cap, f: f }; return !f; });
    arrange(rows, pick.cap);
    var kids = [].slice.call(rows.children, 1), base = parseFloat(getComputedStyle(rows).rowGap) || 0;
    var gaps = Math.max(0, kids.length - 1) * base, spare = innerHeight - m - C.board.offsetHeight - title.offsetHeight;
    if (!(opts && opts.embed) && spare > 1 && gaps > 0) root.style.setProperty("--at-row-space", (base * (gaps + spare) / gaps).toFixed(1) + "px");
    rewire();
  }
  return { fit: fit, rewire: rewire, reveal: reveal };
};
