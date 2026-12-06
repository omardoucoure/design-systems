window.AtlasRoute = (function () {
  var SIDE = 150, JOG = 100, OFF = 5000, BEND = 40, CROSS = 90, SHARE = -0.3, NEAR = 1500;

  function hits(a, b, R) {
    var x1 = Math.min(a[0], b[0]), x2 = Math.max(a[0], b[0]), y1 = Math.min(a[1], b[1]), y2 = Math.max(a[1], b[1]);
    return x2 > R.l + 0.5 && x1 < R.r - 0.5 && y2 > R.t + 0.5 && y1 < R.b - 0.5;
  }
  function insideAny(x, y, obs) { return obs.some(function (R) { return x > R.l - 1 && x < R.r + 1 && y > R.t - 1 && y < R.b + 1; }); }
  function uniq(v) { v.sort(function (a, b) { return a.v - b.v || a.k - b.k; }); var out = []; v.forEach(function (x) { var l = out[out.length - 1]; if (l && x.v - l.v <= 0.75) l.k = Math.min(l.k, x.k); else out.push({ v: x.v, k: x.k }); }); return out; }
  function overlap(a1, a2, b1, b2) { return Math.min(a2, b2) - Math.max(a1, b1); }

  function channels(obs, W, H, lane, horizontal) {
    var lo = horizontal ? "t" : "l", hi = horizontal ? "b" : "r", plo = horizontal ? "l" : "t", phi = horizontal ? "r" : "b", c = horizontal ? "cy" : "cx", max = horizontal ? H : W;
    var edge = [{ lo: -1e9, hi: 0, plo: -1e9, phi: 1e9 }, { lo: max, hi: 1e9, plo: -1e9, phi: 1e9 }].concat(obs.map(function (o) { return { lo: o[lo], hi: o[hi], plo: o[plo], phi: o[phi] }; }));
    var out = [];
    edge.forEach(function (A) {
      var best = null;
      edge.forEach(function (B) {
        if (B.lo < A.hi - 0.5 || overlap(A.plo, A.phi, B.plo, B.phi) <= 1) return;
        if (!best || B.lo < best.lo) best = B;
      });
      if (!best) return;
      var a = Math.max(A.hi, 0), b = Math.min(best.lo, max), m = (a + b) / 2;
      if (b - a < 4) return;
      out.push({ v: m, k: 0 });
    });
    obs.forEach(function (o) { out.push({ v: o[c], k: 0 }); });
    return uniq(out);
  }

  function Graph(obs, W, H, lane) {
    var cx = channels(obs, W, H, lane, false), cy = channels(obs, W, H, lane, true), xs = cx.map(function (c) { return c.v; }), ys = cy.map(function (c) { return c.v; }), nx = xs.length, ny = ys.length;
    var ok = new Uint8Array(nx * ny), right = new Uint8Array(nx * ny), down = new Uint8Array(nx * ny);
    for (var j = 0; j < ny; j++) for (var i = 0; i < nx; i++) ok[j * nx + i] = insideAny(xs[i], ys[j], obs) ? 0 : 1;
    var offR = new Uint8Array(nx * ny), offD = new Uint8Array(nx * ny);
    for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) {
      var n = j * nx + i; if (!ok[n]) continue;
      if (i + 1 < nx && ok[n + 1]) { right[n] = obs.some(function (R) { return hits([xs[i], ys[j]], [xs[i + 1], ys[j]], R); }) ? 0 : 1; offR[n] = offCentre(obs, false, ys[j], xs[i], xs[i + 1]); }
      if (j + 1 < ny && ok[n + nx]) { down[n] = obs.some(function (R) { return hits([xs[i], ys[j]], [xs[i], ys[j + 1]], R); }) ? 0 : 1; offD[n] = offCentre(obs, true, xs[i], ys[j], ys[j + 1]); }
    }
    return { xs: xs, ys: ys, nx: nx, ny: ny, ok: ok, right: right, down: down, offR: offR, offD: offD, obs: obs, lane: lane };
  }
  function offCentre(obs, v, c, lo, hi) {
    var a = -Infinity, z = Infinity;
    obs.forEach(function (o) {
      if (v ? !(o.t < hi - 1 && o.b > lo + 1) : !(o.l < hi - 1 && o.r > lo + 1)) return;
      var e0 = v ? o.r : o.b, e1 = v ? o.l : o.t;
      if (e0 <= c + 0.5) a = Math.max(a, e0); if (e1 >= c - 0.5) z = Math.min(z, e1);
    });
    return isFinite(a) && isFinite(z) && z - a < 120 && Math.abs(c - (a + z) / 2) > 1 ? 1 : 0;
  }

  function ports(G, R, O, seen, placed) {
    var out = [], lines = placed.map(function (s) { return s.v ? [s.c, R.cy] : [R.cx, s.c]; });
    [[R.cx, R.cy]].forEach(function (c) {
      var x = c[0], y = c[1];
      if (x > R.l + 14 && x < R.r - 14) { out.push({ p: [x, R.t], d: 3 }); out.push({ p: [x, R.b], d: 2 }); }
      if (y > R.t + 14 && y < R.b - 14) { out.push({ p: [R.l, y], d: 1 }); out.push({ p: [R.r, y], d: 0 }); }
    });
    return out.map(function (pt) { pt.panel = R.panel; pt.n = attach(G, pt); return pt; }).filter(function (pt) { return pt.n >= 0; });
  }
  function attach(G, pt) {
    var x = pt.p[0], y = pt.p[1], vert = pt.d >= 2, line = vert ? G.xs : G.ys, along = vert ? G.ys : G.xs, c = vert ? x : y, at = vert ? y : x;
    var fixed = line.findIndex(function (v) { return Math.abs(v - c) < 0.8; }); if (fixed < 0) return -1;
    var step = pt.d === 3 || pt.d === 1 ? -1 : 1, k = step < 0 ? lastBelow(along, at) : firstAbove(along, at);
    var obs = G.obs.filter(function (R) { return R.id !== pt.panel; });
    for (; k >= 0 && k < along.length; k += step) {
      var n = vert ? k * G.nx + fixed : fixed * G.nx + k, q = vert ? [x, along[k]] : [along[k], y];
      if (obs.some(function (R) { return hits(pt.p, q, R); })) return -1;
      if (G.ok[n]) return n;
    }
    return -1;
  }
  function lastBelow(v, x) { for (var i = v.length - 1; i >= 0; i--) if (v[i] < x - 0.5) return i; return -1; }
  function firstAbove(v, x) { for (var i = 0; i < v.length; i++) if (v[i] > x + 0.5) return i; return -1; }

  function Heap() { this.a = []; }
  Heap.prototype.push = function (c, s) { var a = this.a; a.push([c, s]); var i = a.length - 1; while (i > 0) { var p = (i - 1) >> 1; if (a[p][0] <= a[i][0]) break; var t = a[p]; a[p] = a[i]; a[i] = t; i = p; } };
  Heap.prototype.pop = function () { var a = this.a, top = a[0], last = a.pop(); if (a.length) { a[0] = last; var i = 0; for (;;) { var l = 2 * i + 1, r = l + 1, m = i; if (l < a.length && a[l][0] < a[m][0]) m = l; if (r < a.length && a[r][0] < a[m][0]) m = r; if (m === i) break; var t = a[m]; a[m] = a[i]; a[i] = t; i = m; } } return top; };

  function segPenalty(p, q, placed, lane) {
    var v = Math.abs(p[0] - q[0]) < 0.1, c = v ? p[0] : p[1], lo = Math.min(v ? p[1] : p[0], v ? q[1] : q[0]), hi = Math.max(v ? p[1] : p[0], v ? q[1] : q[0]), pen = 0, share = 0;
    for (var s = 0; s < placed.length; s++) {
      var o = placed[s];
      if (o.v === v) {
        var ov = overlap(lo, hi, o.lo, o.hi), dc = Math.abs(o.c - c);
        if (ov > 1) { if (dc < 0.5) share = Math.max(share, ov); else if (dc < lane - 0.5) pen += NEAR; }
        if (ov > -1 && dc >= 0.5 && dc < 2 * lane) pen += JOG;
      } else if (o.c > lo + 0.5 && o.c < hi - 0.5 && c > o.lo + 0.5 && c < o.hi - 0.5) pen += CROSS;
    }
    return pen + SHARE * share;
  }
  var STEP = [[1, 0], [-1, 0], [0, 1], [0, -1]];
  function neighbor(G, n, d) {
    var i = n % G.nx, j = (n - i) / G.nx;
    if (d === 0) return i + 1 < G.nx && G.right[n] ? n + 1 : -1;
    if (d === 1) return i > 0 && G.right[n - 1] ? n - 1 : -1;
    if (d === 2) return j + 1 < G.ny && G.down[n] ? n + G.nx : -1;
    return j > 0 && G.down[n - G.nx] ? n - G.nx : -1;
  }
  function pt(G, n) { var i = n % G.nx; return [G.xs[i], G.ys[(n - i) / G.nx]]; }
  function dist(a, b) { return Math.abs(a[0] - b[0]) + Math.abs(a[1] - b[1]); }

  function shortest(G, A, B, placed, seen) {
    var src = ports(G, A, B, seen, placed), dst = ports(G, B, A, seen, placed), size = G.nx * G.ny * 4, cost = new Float64Array(size).fill(Infinity), prev = new Int32Array(size).fill(-1), from = new Int32Array(size).fill(-1), heap = new Heap();
    src.forEach(function (P, si) {
      var q = pt(G, P.n), c = dist(P.p, q) + segPenalty(P.p, q, placed, G.lane) + (P.d < 2 ? SIDE : 0), s = P.n * 4 + P.d;
      if (c < cost[s]) { cost[s] = c; from[s] = si; heap.push(c, s); }
    });
    var goal = {}; dst.forEach(function (P, di) { (goal[P.n] = goal[P.n] || []).push(di); });
    var best = Infinity, bestEnd = null;
    while (heap.a.length) {
      var top = heap.pop(), c0 = top[0], s0 = top[1];
      if (c0 > cost[s0] || c0 >= best) continue;
      var n = s0 >> 2, d0 = s0 & 3, here = pt(G, n);
      (goal[n] || []).forEach(function (di) {
        var P = dst[di], inward = P.d ^ 1, c = c0 + dist(here, P.p) + (d0 !== inward ? BEND : 0) + segPenalty(here, P.p, placed, G.lane) + (P.d < 2 ? SIDE : 0);
        var straightIn = (inward >= 2 ? Math.abs(here[0] - P.p[0]) < 0.1 : Math.abs(here[1] - P.p[1]) < 0.1);
        if (straightIn && c < best) { best = c; bestEnd = { s: s0, di: di }; }
      });
      for (var d = 0; d < 4; d++) {
        if ((d ^ 1) === d0) continue;
        var m = neighbor(G, n, d); if (m < 0) continue;
        var there = pt(G, m), off = d === 0 ? G.offR[n] : d === 1 ? G.offR[m] : d === 2 ? G.offD[n] : G.offD[m], c1 = c0 + dist(here, there) + off * OFF + (d !== d0 ? BEND : 0) + segPenalty(here, there, placed, G.lane), s1 = m * 4 + d;
        if (c1 < cost[s1]) { cost[s1] = c1; prev[s1] = s0; from[s1] = from[s0]; heap.push(c1, s1); }
      }
    }
    if (!bestEnd) return null;
    var path = [dst[bestEnd.di].p], s = bestEnd.s;
    while (s >= 0) { path.push(pt(G, s >> 2)); if (prev[s] < 0) break; s = prev[s]; }
    path.push(src[from[bestEnd.s]].p);
    return simplify(path.reverse());
  }
  function simplify(p) {
    var out = [p[0]];
    for (var i = 1; i < p.length; i++) {
      var a = out[out.length - 1], b = p[i]; if (dist(a, b) < 0.1) continue;
      if (out.length >= 2) { var z = out[out.length - 2]; if ((Math.abs(z[0] - a[0]) < 0.1 && Math.abs(a[0] - b[0]) < 0.1) || (Math.abs(z[1] - a[1]) < 0.1 && Math.abs(a[1] - b[1]) < 0.1)) { out[out.length - 1] = b; continue; } }
      out.push(b);
    }
    return out;
  }
  function key(p) { return p[0].toFixed(1) + "," + p[1].toFixed(1); }
  function segs(path) { var out = []; for (var i = 1; i < path.length; i++) { var p = path[i - 1], q = path[i], v = Math.abs(p[0] - q[0]) < 0.1; out.push({ v: v, c: v ? p[0] : p[1], lo: Math.min(v ? p[1] : p[0], v ? q[1] : q[0]), hi: Math.max(v ? p[1] : p[0], v ? q[1] : q[0]) }); } return out; }

  function direct(A, B, obstacles) {
    if (A.panel !== B.panel) return null;
    var p, q;
    if (Math.abs(A.cx - B.cx) < 0.8) { p = B.t > A.b ? [A.cx, A.b] : [A.cx, A.t]; q = B.t > A.b ? [B.cx, B.t] : [B.cx, B.b]; }
    else if (Math.abs(A.cy - B.cy) < 0.8) { p = B.l > A.r ? [A.r, A.cy] : [A.l, A.cy]; q = B.l > A.r ? [B.l, B.cy] : [B.r, B.cy]; }
    else return null;
    return obstacles.some(function (R) { return R.id !== A.id && R.id !== B.id && hits(p, q, R); }) ? null : [p, q];
  }
  function routeAll(pairs, boxes, obstacles, panels, W, H, lane) {
    var routes = {}, placed = [], failed = [], seen = {}, G = Graph(obstacles.concat(panels), W, H, lane);
    pairs.forEach(function (pr) {
      var k = pr[0] + ">" + pr[1], rk = pr[1] + ">" + pr[0];
      if (routes[k] || routes[rk]) return;
      var A = boxes[pr[0]], B = boxes[pr[1]];
      var path = direct(A, B, obstacles) || shortest(G, A, B, placed, seen);
      if (!path) { failed.push(k); path = [[A.cx, A.b], [B.cx, B.t]]; }
      routes[k] = path; placed = placed.concat(segs(path)); (seen[A.id] = seen[A.id] || []).push(path[0]); (seen[B.id] = seen[B.id] || []).push(path[path.length - 1]);
    });
    return { routes: routes, failed: failed };
  }

  return { routeAll: routeAll, hits: hits, segs: segs };
})();
