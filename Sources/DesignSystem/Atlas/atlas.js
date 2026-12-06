(function () {
  var NS = "http://www.w3.org/2000/svg", D = window.ATLAS, R = window.AtlasRoute;
  var PAD = 0, LOOPS = 0, SPEED = 0.1, MAX_HOP = 2200, STEP = 1800, WAIT = 3000, HOLD = 2400, TYPE = 30, LOG = 6, ZOOM = 2.2;
  var PACE = D.pace || 1; SPEED /= PACE; MAX_HOP *= PACE; STEP *= PACE; WAIT *= PACE; HOLD *= PACE;
  var PALETTE = ["--semantic-info", "--semantic-success", "--semantic-warn", "--s-100"];
  var $ = function (id) { return document.getElementById(id); };
  var LIVE = /[?&]live\b/.test(location.search) && !!window.AtlasLive;
  var EMBED = /[?&]embed\b/.test(location.search) || window.ATLAS_EMBED === true, ENDED = false;
  var stage, board, wires, fx, glow, S = 1, T = 0, ROUTES = {}, FAILED = [], DOCK = null, CARDS = {}, ELEMS = [], RUNS = [], HIST = {}, cur = 0, okUntil = {};

  function el(tag, cls, parent, text) { var e = document.createElement(tag); if (cls) e.className = cls; if (text != null) e.textContent = text; if (parent) parent.appendChild(e); return e; }
  function svg(parent, tag, attrs) { var e = document.createElementNS(NS, tag); for (var k in attrs) e.setAttribute(k, attrs[k]); parent.appendChild(e); return e; }
  function esc(t) { return String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;"); }

  function panel(p, parent) {
    var pe = el("section", "at-panel" + (p.cards.every(function (c) { return c.kind === "terminal" || c.kind === "chat" || c.kind === "device"; }) ? " is-bare" : ""), parent); pe.id = p.id; pe.dataset.dir = p.dir || "col"; if (p.cols) pe.style.setProperty("--cols", p.cols);
    if (p.title && !pe.classList.contains("is-bare")) el("h2", "at-head", pe, p.title);
    var cs = el("div", "at-cards", pe); p.cards.forEach(function (c) { card(c, cs); });
  }
  function card(c, parent) {
    CARDS[c.id] = c;
    if (c.kind === "device") {
      var d = el("div", "at-card at-device", parent); d.id = c.id;
      d._screen = el("div", "at-screen", d); d._imgs = {}; show(d, c.screen); return;
    }
    if (c.kind === "chat") {
      var m = el("div", "at-card at-term at-chat", parent); m.id = c.id; m.style.setProperty("--at-lines", c.lines || 4);
      el("div", "at-chat-bar", m, c.title);
      m._log = el("div", "at-log", m); return;
    }
    if (c.kind === "terminal") {
      var t = el("div", "at-card at-term", parent); t.id = c.id; t.style.setProperty("--at-lines", c.lines || 4);
      var bar = el("div", "cdw-bar", t); el("span", "", bar, c.title);
      t._log = el("pre", "at-log", t); return;
    }
    var e = el("div", "at-card" + (c.kind === "human" ? " is-human" : ""), parent); e.id = c.id;
    el("b", "", e, c.title); el("span", "at-mark", e, "✓");
    e._det = el("small", "at-det", e); e._sub = c.sub || "";
    var b = el("div", "at-bar", e); el("span", "", b);
    ELEMS.push(e);
  }
  function show(d, src) {
    if (!src || d._on === src) return;
    if (!d._imgs[src]) { var im = el("img", Object.keys(d._imgs).length ? "" : "is-base", d._screen); im.src = src; im.alt = ""; d._imgs[src] = im; }
    for (var k in d._imgs) d._imgs[k].classList.toggle("is-on", k === src);
    d._on = src;
  }
  function screens() {
    [].forEach.call(board.querySelectorAll(".at-device"), function (d) {
      var src = CARDS[d.id].screen;
      RUNS.forEach(function (R) { if (R.phase === "wait") return; R.f.steps.forEach(function (s, k) { if (s.screen && k <= R.i) src = s.screen; }); });
      show(d, src);
    });
  }
  function untangle() {
    var panels = [], nb = {};
    (function walk(x) { if (Array.isArray(x)) x.forEach(walk); else if (x && x.cards) panels.push(x); })(D.rows);
    pairs().forEach(function (p) { (nb[p[0]] = nb[p[0]] || []).push(p[1]); (nb[p[1]] = nb[p[1]] || []).push(p[0]); });
    for (var k = 0; k < 4; k++) {
      var at = {}, home = {};
      panels.forEach(function (p) { p.cards.forEach(function (c, i) { at[c.id] = p.cards.length > 1 ? i / (p.cards.length - 1) : 0.5; home[c.id] = p; }); });
      panels.forEach(function (p) {
        var key = {};
        p.cards.forEach(function (c) { var o = (nb[c.id] || []).filter(function (n) { return home[n] && home[n] !== p; }).map(function (n) { return at[n]; }); key[c.id] = o.length ? o.reduce(function (s, v) { return s + v; }, 0) / o.length : at[c.id]; });
        p.cards = p.cards.slice().sort(function (a, b) { return key[a.id] - key[b.id]; });
      });
    }
  }
  function build() {
    if (D.generated) untangle();
    stage = el("div", "at-stage", document.body);
    board = el("div", "at-board", stage);
    wires = svg(board, "svg", { "class": "at-wires", "aria-hidden": "true" });
    if (D.title) el("h1", "at-title", board, D.title);
    var rows = el("div", "at-rows", board);
    if (EMBED) { document.documentElement.classList.add("is-native", "is-embed"); el("div", "at-row at-dock", rows); }
    D.rows.forEach(function (row) {
      var r = el("div", "at-row", rows);
      row.forEach(function (p) {
        if (!Array.isArray(p)) return panel(p, r);
        var st = el("div", "at-stack", r); p.forEach(function (q) { if (!Array.isArray(q)) return panel(q, st); var nr = el("div", "at-row", st); q.forEach(function (x) { panel(x, nr); }); });
      });
    });
    fx = svg(board, "svg", { "class": "at-fx", "aria-hidden": "true" });
    var f = svg(svg(fx, "defs", {}), "filter", { id: "at-glow", x: "-300%", y: "-300%", width: "700%", height: "700%" });
    glow = svg(f, "feGaussianBlur", { stdDeviation: "2.4", result: "b" });
    var mg = svg(f, "feMerge", {}); svg(mg, "feMergeNode", { "in": "b" }); svg(mg, "feMergeNode", { "in": "SourceGraphic" });
  }

  function gap() { return parseFloat(getComputedStyle(board).paddingTop); }
  function fit() { document.documentElement.style.setProperty("--sc", 1); }
  function box(e) {
    var b = board.getBoundingClientRect(), r = e.getBoundingClientRect();
    var x = (r.left - b.left) / S, y = (r.top - b.top) / S, w = r.width / S, h = r.height / S;
    return { id: e.id, l: x, t: y, r: x + w, b: y + h, cx: x + w / 2, cy: y + h / 2 };
  }
  function ids(s) { return Array.isArray(s.at) ? s.at : [s.at]; }
  function liveOf(s, id) { return (Array.isArray(s.live) ? s.live : (s.live || {})[id]) || []; }
  function sumOf(s, id) { return s.sum && typeof s.sum === "object" ? s.sum[id] : s.sum; }
  function hops(s, n) { var out = []; ids(s).forEach(function (a) { ids(n).forEach(function (b) { if (a !== b) out.push([a, b]); }); }); return out; }
  function withLinks(flows) { return flows.concat((D.links || []).map(function (l) { return { steps: [{ at: l[0] }, { at: l[1] }] }; })); }
  function pairs() {
    var out = [];
    withLinks(D.flows).forEach(function (f) { f.steps.forEach(function (s, i) { var n = f.steps[i + 1]; if (n) out = out.concat(hops(s, n)); }); });
    return out;
  }
  function route() {
    var boxes = {}, obstacles = [].map.call(board.querySelectorAll(".at-card, .at-head, .at-title"), function (e) { var b = box(e); if (e.id) { boxes[e.id] = b; b.panel = e.closest(".at-panel").id; } else b.id = ""; return b; });
    var panels = [].map.call(board.querySelectorAll(".at-panel"), box), W = board.offsetWidth, k = DOCK && DOCK();
    if (k) { k.panel = k.id; boxes[k.id] = k; obstacles = obstacles.filter(function (o) { return o.id !== k.id; }).concat([k]); panels = panels.filter(function (p) { return p.id !== k.home; }); W = k.r; }
    var r = R.routeAll(pairs(), boxes, obstacles, panels, W, board.offsetHeight, gap());
    ROUTES = r.routes; FAILED = r.failed;
  }
  function path(a, b) { return ROUTES[a + ">" + b] || (ROUTES[b + ">" + a] || []).slice().reverse(); }
  function d(pts) { return pts.map(function (p, i) { return (i ? "L" : "M") + p[0].toFixed(1) + " " + p[1].toFixed(1); }).join(" "); }

  function drawWires(flows) {
    wires.setAttribute("viewBox", "0 0 " + board.offsetWidth + " " + board.offsetHeight); fx.setAttribute("viewBox", wires.getAttribute("viewBox"));
    wires.innerHTML = "";
    var defs = svg(wires, "defs", {});
    [["at-ah", "auto", 8], ["at-ahs", "auto-start-reverse", 8], ["at-ah-sm", "auto", 5], ["at-ahs-sm", "auto-start-reverse", 5]].forEach(function (m) { svg(svg(defs, "marker", { id: m[0], viewBox: "0 0 10 10", refX: "9", refY: "5", markerWidth: m[2], markerHeight: m[2], markerUnits: "strokeWidth", orient: m[1] }), "path", { d: "M0 0L10 5L0 10z" }); });
    var rad = parseFloat(getComputedStyle(board.querySelector(".at-panel")).borderTopLeftRadius);
    [].forEach.call(board.querySelectorAll(".at-panel:not(.is-bare)"), function (p) { var B = box(p); svg(wires, "rect", { "class": "at-fill", x: B.l, y: B.t, width: B.r - B.l, height: B.b - B.t, rx: rad }); });
    var dir = {};
    withLinks(flows).forEach(function (flow) { flow.steps.forEach(function (s, i) { var n = flow.steps[i + 1]; if (!n) return; hops(s, n).forEach(function (h) { var f = h[0] + ">" + h[1], k = ROUTES[f] ? f : h[1] + ">" + h[0]; dir[k] = dir[k] || {}; dir[k][k === f ? "fwd" : "back"] = true; }); }); });
    var tracks = {};
    Object.keys(dir).forEach(function (k) {
      var a = { "class": "wire", d: d(ROUTES[k]) };
      var R = ROUTES[k], short = function (p, q) { return Math.abs(p[0] - q[0]) + Math.abs(p[1] - q[1]) < 24 ? "-sm" : ""; };
      if (dir[k].fwd) a["marker-end"] = "url(#at-ah" + short(R[R.length - 1], R[R.length - 2]) + ")";
      if (dir[k].back) a["marker-start"] = "url(#at-ahs" + short(R[0], R[1]) + ")";
      svg(wires, "path", a);
      var pts = dir[k].fwd ? ROUTES[k] : ROUTES[k].slice().reverse();
      for (var i = 1; i < pts.length; i++) {
        var p = pts[i - 1], q = pts[i], v = Math.abs(p[0] - q[0]) < 0.1, c = v ? p[0] : p[1], s0 = v ? p[1] : p[0], s1 = v ? q[1] : q[0], tk = (v ? "v" : "h") + c.toFixed(1);
        (tracks[tk] = tracks[tk] || { v: v, c: c, iv: [] }).iv.push([Math.min(s0, s1), Math.max(s0, s1), s1 >= s0]);
      }
    });
    Object.keys(tracks).forEach(function (tk) {
      var t = tracks[tk], m = [];
      t.iv.sort(function (x, y) { return x[0] - y[0]; }).forEach(function (x) { var l = m[m.length - 1]; if (l && x[0] <= l[1] + 0.5) l[1] = Math.max(l[1], x[1]); else m.push(x.slice()); });
      m.forEach(function (x) { var a = x[2] ? x[0] : x[1], b = x[2] ? x[1] : x[0]; svg(wires, "path", { "class": "flow", d: d(t.v ? [[t.c, a], [t.c, b]] : [[a, t.c], [b, t.c]]) }); });
    });
  }

  function len(pts) { var L = 0; for (var i = 1; i < pts.length; i++) L += Math.abs(pts[i][0] - pts[i - 1][0]) + Math.abs(pts[i][1] - pts[i - 1][1]); return L; }
  function at(pts, u) {
    u = Math.max(0, u);
    for (var i = 1; i < pts.length; i++) { var s = Math.abs(pts[i][0] - pts[i - 1][0]) + Math.abs(pts[i][1] - pts[i - 1][1]); if (u <= s) { var f = s ? u / s : 0; return [pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * f, pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * f]; } u -= s; }
    return pts[pts.length - 1];
  }
  function makeDot(color) {
    var g = svg(fx, "g", { "class": "dot", visibility: "hidden", style: "--c: var(" + color + ")" });
    return { g: g, tr: [0, 1, 2].map(function (i) { return svg(g, "circle", { "class": "tr tr" + i }); }), head: svg(g, "circle", { "class": "hd" }) };
  }
  function drawDot(dot, pts, u) {
    var h = at(pts, u), k = 1 / S;
    dot.head.setAttribute("r", 4.6 * k); dot.head.setAttribute("cx", h[0]); dot.head.setAttribute("cy", h[1]);
    for (var i = 0; i < 3; i++) { var q = at(pts, u - 7 * k * (i + 1)); dot.tr[i].setAttribute("r", (3.4 - i * 0.6) * k); dot.tr[i].setAttribute("cx", q[0]); dot.tr[i].setAttribute("cy", q[1]); }
  }

  function isTerm(id) { return CARDS[id] && (CARDS[id].kind === "terminal" || CARDS[id].kind === "chat"); }
  function need(R, s, i) { if (s.ms != null) return s.ms * PACE; if (i === 0 && isTerm(ids(s)[0])) return 900 + (R.f.title || "").length * TYPE + 1400; if (i === R.f.steps.length - 1 && isTerm(ids(s)[0]) && s.say) return Math.max(STEP, (1200 + s.say.join("").length * 20) * PACE); return s.wait ? WAIT : STEP; }
  function runner(n, delay) { var f = D.flows[n]; return { f: f, n: n, i: 0, phase: delay ? "wait" : "dwell", e: 0, delay: delay, hops: [], dots: [], color: f.color || PALETTE[n % PALETTE.length] }; }
  function start(n) {
    var branch = !D.together && RUNS.length && D.flows[n].title === "";
    HIST = branch ? logs(99) : {};
    RUNS.forEach(function (R) { R.dots.forEach(function (x) { x.g.remove(); }); });
    cur = n; okUntil = {};
    RUNS = D.together ? D.flows.map(function (f, k) { return runner(k, f.delay != null ? f.delay : k * STEP / 2); }) : [runner(n, 0)];
    drawWires(RUNS.map(function (R) { return R.f; }));
    [].forEach.call(board.querySelectorAll(".at-term"), function (t) { t._log.innerHTML = ""; });
  }
  function step(R, dt) {
    while (dt > 0) {
      if (R.phase === "wait") { if (R.e + dt < R.delay) { R.e += dt; return; } dt -= R.delay - R.e; R.phase = "dwell"; R.e = 0; continue; }
      if (R.phase === "rest") { R.e += dt; return; }
      var s = R.f.steps[R.i];
      if (R.phase === "dwell") {
        var nd = need(R, s, R.i);
        if (R.e + dt < nd) { R.e += dt; return; }
        dt -= nd - R.e; ids(s).forEach(function (id) { okUntil[id] = T + 600; });
        var nx = R.f.steps[R.i + 1];
        if (!nx) { R.phase = "rest"; R.e = 0; R.done = true; return; }
        R.hops = hops(s, nx).map(function (h) { var pts = path(h[0], h[1]), L = len(pts); return { pts: pts, len: L, u: 0, v: Math.max(SPEED, L / MAX_HOP) }; });
        if (!R.hops.length) { R.i++; R.e = 0; continue; }
        while (R.dots.length < R.hops.length) R.dots.push(makeDot(R.color));
        R.phase = "move";
      } else {
        var rem = Math.max.apply(null, R.hops.map(function (h) { return (h.len - h.u) / h.v; }));
        if (dt < rem) { R.hops.forEach(function (h) { h.u = Math.min(h.len, h.u + dt * h.v); }); return; }
        dt -= rem; R.i++; R.phase = "dwell"; R.e = 0;
      }
    }
  }
  function advance(dt) {
    RUNS.forEach(function (R) { step(R, dt); });
    if (RUNS.every(function (R) { return R.phase === "rest"; }) && Math.min.apply(null, RUNS.map(function (R) { return R.e; })) > HOLD) { var nx = D.together ? 0 : (cur + 1) % D.flows.length; if (EMBED && nx === 0) return finish(); if (nx === 0) LOOPS++; start(nx); }
  }
  function hold() { RUNS.forEach(function (R) { R.phase = "wait"; R.delay = Infinity; R.e = 0; }); }
  function finish() { if (ENDED) return; ENDED = true; document.dispatchEvent(new Event("atlas:ended"));
  }

  function chatLog(R, id, max) {
    var q = R.f.steps, h = [], title = R.f.title || "", first = ids(q[0]).indexOf(id) >= 0, mark = RUNS.length > 1 || D.flows.some(function (f) { return f.title === ""; }) ? '<span class="at-dot" style="background: var(' + R.color + ')"></span>' : "";
    if (R.phase === "wait") return [];
    var typing = first && R.i === 0 && R.phase === "dwell" ? Math.max(0, Math.floor((R.e - 600) / TYPE)) : title.length;
    if (first && title) h.push('<div class="at-msg is-user">' + esc(title.slice(0, typing)) + (typing < title.length ? "▌" : "") + "</div>");
    for (var k = 0; k <= R.i && k < q.length; k++) {
      if (ids(q[k]).indexOf(id) < 0) continue;
      var said = k > 0 ? (q[k].say || (q[k].sum ? [q[k].sum] : [])) : [];
      if (said.length) h.push('<div class="at-msg is-agent">' + said.map(function (l) { return l.charAt(0) === "·" ? '<span class="at-src">' + esc(l.slice(1).trim()) + "</span>" : esc(l.replace(/^⎿\s*/, "")); }).join("") + "</div>");
      var nx = q[k + 1], ready = k < R.i || R.phase !== "dwell" || R.e > need(R, q[k], k) * 0.5;
      if (nx && ids(nx).indexOf(id) < 0 && ready && (k > 0 || typing >= title.length)) h.push('<div class="at-step">' + mark + esc(ids(nx).map(function (x) { return CARDS[x].title; }).join(" · ")) + "…</div>");
    }
    return h.slice(-max);
  }
  function termLog(R, id, max) {
    if (CARDS[id].kind === "chat") return chatLog(R, id, max);
    var q = R.f.steps, h = [], title = R.f.title || "", first = ids(q[0]).indexOf(id) >= 0, mark = RUNS.length > 1 || D.flows.some(function (f) { return f.title === ""; }) ? '<span style="color: var(' + R.color + ')">●</span> ' : "";
    if (R.phase === "wait") return [];
    var typing = first && R.i === 0 && R.phase === "dwell" ? Math.max(0, Math.floor((R.e - 600) / TYPE)) : title.length;
    if (first && title) h.push(mark + '<span class="cd-k">&gt;</span> ' + esc(title.slice(0, typing)) + (typing < title.length ? '<span class="cd-p">▌</span>' : ""));
    for (var k = 0; k <= R.i && k < q.length; k++) {
      if (ids(q[k]).indexOf(id) < 0) continue;
      if (k > 0) (q[k].say || (q[k].sum ? [q[k].sum] : [])).forEach(function (l, j) { h.push(mark + '<span class="cd-p">' + (j ? "  " : "⎿ ") + '</span>' + (l.charAt(0) === "·" ? '<span class="cd-s">' + esc(l) + "</span>" : esc(l))); });
      var nx = q[k + 1], ready = k < R.i || R.phase !== "dwell" || R.e > need(R, q[k], k) * 0.5;
      if (nx && ids(nx).indexOf(id) < 0 && ready && (k > 0 || typing >= title.length)) h.push(mark + '<span class="cd-f">⏺ ' + esc(ids(nx).map(function (x) { return CARDS[x].title; }).join(" · ")) + "</span>");
    }
    return h.slice(-max);
  }
  function logs(per) { var out = {}; [].forEach.call(board.querySelectorAll(".at-term"), function (t) { out[t.id] = (HIST[t.id] || []).length && per === 99 ? HIST[t.id].concat([].concat.apply([], RUNS.map(function (R) { return termLog(R, t.id, per); }))) : [].concat.apply([], RUNS.map(function (R) { return termLog(R, t.id, per); })); }); return out; }
  function lastSum(R, id) { var out = ""; if (R.phase === "wait") return out; R.f.steps.slice(0, R.i + (R.phase === "dwell" && !R.done ? 0 : 1)).forEach(function (s) { if (ids(s).indexOf(id) >= 0 && sumOf(s, id)) out = sumOf(s, id); }); return out; }
  function say(e, txt) { if (txt === e._det.textContent) return; e._det.textContent = txt; e._det.classList.remove("is-in"); void e._det.offsetWidth; e._det.classList.add("is-in"); }
  function render() {
    var used = [].concat.apply([], RUNS.map(function (R) { return [].concat.apply([], R.f.steps.map(ids)); }));
    RUNS.forEach(function (R) { R.dots.forEach(function (dot, i) { var h = R.phase === "move" && R.hops[i] && R.hops[i].u < R.hops[i].len - 0.5 && R.hops[i]; dot.g.setAttribute("visibility", h ? "visible" : "hidden"); if (h) drawDot(dot, h.pts, h.u); }); });
    screens();
    var L = logs(Math.max(2, Math.floor(LOG / RUNS.length)));
    [].forEach.call(board.querySelectorAll(".at-term"), function (t) { var h = (HIST[t.id] || []).concat(L[t.id]).slice(-LOG).join("\n"); if (t._log.innerHTML !== h) t._log.innerHTML = h; });
    ELEMS.forEach(function (e) {
      var R = RUNS.filter(function (x) { return x.phase === "dwell" && !x.done && ids(x.f.steps[x.i]).indexOf(e.id) >= 0; })[0], s = R && R.f.steps[R.i];
      var live = !!R, f = live ? Math.min(1, R.e / need(R, s, R.i)) : 1, on = used.indexOf(e.id) >= 0, done = RUNS.map(function (x) { return lastSum(x, e.id); }).filter(Boolean).pop() || "";
      e.classList.toggle("is-ok", !live && (okUntil[e.id] || 0) > T);
      e.classList.toggle("is-off", !on); e.classList.toggle("is-fin", !!done && !live); e.classList.toggle("is-run", live);
      var b = e.querySelector(".at-bar span"); b.parentNode.classList.toggle("is-out", !live); if (live) { b.style.width = (f * 100).toFixed(1) + "%"; e.style.setProperty("--cut", (f * e.offsetWidth - PAD).toFixed(1) + "px"); }
      var l = live ? liveOf(s, e.id) : [];
      say(e, live ? l[Math.min(l.length - 1, Math.floor(f * l.length))] || "" : done || e._sub || (on ? "upcoming" : "not used here"));
    });
  }

  var CAM = { on: false, x: null, y: 0, z: 1, tx: 0, ty: 0 };
  function local(q) { var b = stage.getBoundingClientRect(); return { l: (q.left - b.left) / CAM.z, t: (q.top - b.top) / CAM.z, r: (q.right - b.left) / CAM.z, b: (q.bottom - b.top) / CAM.z }; }
  function termBox(e) { var q = local(e.getBoundingClientRect()), rg = document.createRange(); rg.selectNodeContents(e._log); var t = local(rg.getBoundingClientRect()); return { l: q.l, t: q.t, r: Math.min(q.r, Math.max(q.l + 420, t.r + 24)), b: q.b }; }
  function camTarget(base) {
    var full = { l: -base.l, t: -base.t, r: innerWidth - base.l, b: innerHeight - base.t, full: true }, R = RUNS[0];
    if (T < 900 || !R || R.phase === "rest" || R.phase === "wait") return full;
    if (R.phase === "move") { var hs = R.hops.map(function (h) { return at(h.pts, h.u); }), xs = hs.map(function (h) { return h[0]; }), ys = hs.map(function (h) { return h[1]; }); return { l: Math.min.apply(null, xs) - 170, r: Math.max.apply(null, xs) + 170, t: Math.min.apply(null, ys) - 170, b: Math.max.apply(null, ys) + 170, move: true }; }
    var list = ids(R.f.steps[R.i]), u = null;
    list.forEach(function (id) { var q = isTerm(id) ? termBox($(id)) : local($(id).getBoundingClientRect()); u = u ? { l: Math.min(u.l, q.l), t: Math.min(u.t, q.t), r: Math.max(u.r, q.r), b: Math.max(u.b, q.b) } : q; });
    return u || full;
  }
  function camStep(dt) {
    if (!CAM.on) return;
    var r = stage.getBoundingClientRect(), base = { l: r.left - CAM.tx, t: r.top - CAM.ty }, W = innerWidth, H = innerHeight, g = camTarget(base), m = 36;
    var z = g.full ? 1 : Math.max(1, Math.min(ZOOM, W / (g.r - g.l + 2 * m), H / (g.b - g.t + 2 * m))), k = 1 - Math.exp(-dt / 450), kp = g.move ? 1 - Math.exp(-dt / 160) : k;
    if (CAM.x === null) { CAM.x = W / 2 - base.l; CAM.y = H / 2 - base.t; }
    CAM.z = Math.exp(Math.log(CAM.z) + (Math.log(z) - Math.log(CAM.z)) * k); CAM.x += ((g.l + g.r) / 2 - CAM.x) * kp; CAM.y += ((g.t + g.b) / 2 - CAM.y) * kp;
    var hw = W / (2 * CAM.z), hh = H / (2 * CAM.z), x = Math.max(-base.l + hw, Math.min(W - base.l - hw, CAM.x)), y = Math.max(-base.t + hh, Math.min(H - base.t - hh, CAM.y));
    CAM.tx = W / 2 - base.l - CAM.z * x; CAM.ty = H / 2 - base.t - CAM.z * y;
    stage.style.transform = "translate(" + CAM.tx + "px," + CAM.ty + "px) scale(" + CAM.z + ")";
  }

  function episode() {
    if (!D.episodes) return;
    if (LIVE) { D.flows = [].concat.apply([], D.episodes.map(function (e) { return e.flows; })); return; }
    var want = new URLSearchParams(location.search).get("ep") || D.episode, ep = D.episodes.filter(function (e) { return e.key === want; })[0] || D.episodes[0];
    D.flows = ep.flows; D.title = ep.label || D.title;
  }
  function details() {
    var panel = el("aside", "at-detail", document.body), shown = null;
    function hide() { shown = null; panel.classList.remove("is-open"); ELEMS.forEach(function (e) { e.classList.remove("is-picked"); }); }
    function open(e) {
      var c = CARDS[e.id], lines = [].concat(c.detail || []);
      panel.innerHTML = ""; shown = e.id;
      var head = el("header", "", panel), t = el("div", "", head); el("b", "", t, c.title); if (c.sub) el("small", "", t, c.sub);
      el("button", "", head, "×").onclick = hide;
      lines.forEach(function (l) { el("p", "at-d-line", panel, l); });
      ELEMS.forEach(function (x) { x.classList.toggle("is-picked", x === e); });
      panel.classList.add("is-open");
    }
    ELEMS.forEach(function (e) { e.style.cursor = "pointer"; e.addEventListener("click", function () { shown === e.id ? hide() : open(e); }); });
    document.addEventListener("keydown", function (k) { if (k.key === "Escape") hide(); });
  }
  function embed() {
    var C = { board: board, stage: stage, scale: function (z) { S = z; }, failed: function () { return FAILED; }, rewire: function () { route(); drawWires(RUNS.length ? RUNS.map(function (R) { return R.f; }) : D.flows); } };
    var F = window.AtlasFit(C, document.createElement("div"), null, true, null, { embed: true }), w = innerWidth;
    F.fit();
    addEventListener("resize", function () { if (innerWidth !== w) { w = innerWidth; F.fit(); } });
  }
  function boot() {
    episode(); build(); fit(); PAD = gap(); route();
    if (LIVE) return window.AtlasLive({ D: D, board: board, CARDS: CARDS, ELEMS: ELEMS, path: path, len: len, makeDot: makeDot, drawDot: drawDot, say: say, routes: function () { return ROUTES; }, failed: function () { return FAILED; }, dock: function (f) { DOCK = f; }, rewire: function () { route(); drawWires(D.flows); }, stage: stage, scale: function (z) { S = z; } });
    if (EMBED) embed();
    start(0); if (EMBED) hold(); render();
    window.atlas = { routes: function () { return ROUTES; }, failed: function () { return FAILED; }, scale: function () { return S; }, play: function (n) { ENDED = false; start(n || 0); render(); }, flows: D.flows.length, pairs: pairs, loops: function () { return LOOPS; }, step: function (dt) { T += dt; advance(dt); render(); camStep(dt); } };
    CAM.on = /[?&]record\b/.test(location.search) && /[?&]zoom\b/.test(location.search); if (CAM.on) stage.style.transformOrigin = "0 0";
    new ResizeObserver(function () { route(); drawWires(RUNS.map(function (R) { return R.f; })); }).observe(board.querySelector(".at-rows"));
    if (/[?&]record\b/.test(location.search)) return;
    details();
    var last = performance.now();
    (function frame(now) { var dt = Math.min(50, now - last); last = now; T += dt; advance(dt); render(); camStep(dt); requestAnimationFrame(frame); })(last);
  }
  (document.fonts && document.fonts.ready ? document.fonts.ready : Promise.resolve()).then(boot);
})();
