window.AtlasText = (function () {
  var NS = "http://www.w3.org/2000/svg", MAIL = /([A-Za-z0-9._%+-]+)@([A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,})/g;
  function esc(t) { return String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;"); }
  function took(ms) { return ms < 1000 ? Math.round(ms) + " ms" : (ms / 1000).toFixed(2) + " s"; }
  function mask(html) { return html.replace(MAIL, '<span class="at-mask" data-v="$1@$2">•••@$2</span>'); }
  function hl(json) {
    return esc(JSON.stringify(json, null, 2)).replace(/("(?:\\.|[^"\\])*")(\s*:)?|\b(true|false|null)\b|-?\d+(?:\.\d+)?(?:e[+-]?\d+)?|[{}\[\],]/g, function (m, str, colon, kw) {
      if (str) return colon ? '<span class="cd-k">' + str + '</span><span class="cd-p">' + colon + "</span>" : '<span class="cd-s">' + str + "</span>";
      if (kw) return '<span class="cd-kw">' + m + "</span>";
      return /^[{}\[\],]$/.test(m) ? '<span class="cd-p">' + m + "</span>" : '<span class="cd-n">' + m + "</span>";
    });
  }
  function pretty(text) {
    return mask(String(text).replace(/```(?:json)?\n?([\s\S]*?)```/g, "$1").split(/\n{2,}/).map(function (part) {
      try { var v = JSON.parse(part); if (v && typeof v === "object") return hl(v); } catch (e) {}
      return esc(part);
    }).join("\n\n"));
  }
  function clock(ev) { return ev && ev.ts ? ev.ts * 1000 : performance.timeOrigin + ((ev && ev._at) || 0); }
  function line(svg, pts, kind) {
    var e = document.createElementNS(NS, "path");
    e.setAttribute("class", kind || "at-lit");
    e.setAttribute("d", pts.map(function (p, i) { return (i ? "L" : "M") + p[0].toFixed(1) + " " + p[1].toFixed(1); }).join(" "));
    svg.appendChild(e);
  }
  function tree(rows) {
    var roots = [], out = [];
    rows.forEach(function (r) { r.kids = []; });
    rows.forEach(function (r) {
      var p = rows.filter(function (q) { return q !== r && q.id === r.from; }).sort(function (a, b) { return Math.abs(a.start - r.start) - Math.abs(b.start - r.start); })[0];
      (p ? p.kids : roots).push(r);
    });
    function lift(r, seen) {
      if (seen.indexOf(r) >= 0) return; seen.push(r);
      r.kids.forEach(function (k) { lift(k, seen); });
      var lo = Math.min.apply(null, r.kids.map(function (k) { return k.start; }).concat([r.start])), hi = Math.max.apply(null, r.kids.map(function (k) { return k.start + k.ms; }).concat([lo + r.ms]));
      r.start = lo; r.ms = hi - lo;
    }
    function walk(r, d, seen) {
      if (seen.indexOf(r) >= 0) return; seen.push(r);
      r.depth = d; out.push(r);
      r.kids.sort(function (a, b) { return a.start - b.start; }).forEach(function (k) { walk(k, d + 1, seen); });
    }
    roots.forEach(function (r) { lift(r, []); });
    roots.sort(function (a, b) { return a.start - b.start; }).forEach(function (r) { walk(r, 0, []); });
    return out.concat(rows.filter(function (r) { return out.indexOf(r) < 0; }));
  }
  function count(n) { return n >= 1e6 ? (n / 1e6).toFixed(1) + "M" : n >= 1e3 ? (n / 1e3).toFixed(1) + "k" : String(Math.round(n)); }
  function spent(list) {
    return list.filter(Boolean).reduce(function (m, u) {
      var inn = (u.input || 0) + (u.cache_read || 0) + (u.cache_write || 0);
      return { total: m.total + inn + (u.output || 0), input: m.input + inn, output: m.output + (u.output || 0), cached: m.cached + (u.cache_read || 0), cost: m.cost + (u.cost_usd || 0), calls: m.calls + 1 };
    }, { total: 0, input: 0, output: 0, cached: 0, cost: 0, calls: 0 });
  }
  function tokens(u) { var t = spent([u]); return t.total ? count(t.input) + " in · " + count(t.output) + " out" + (t.input ? " · " + Math.round(t.cached / t.input * 100) + "% cached" : "") : ""; }
  function mark(x) { return x < 1000 ? Math.round(x) + " ms" : +(x / 1000).toFixed(2) + " s"; }
  function step(span) { var raw = span / 4.5, p = Math.pow(10, Math.floor(Math.log10(raw))), m = raw / p; return (m <= 1 ? 1 : m <= 2 ? 2 : m <= 5 ? 5 : 10) * p; }
  function timeline(rows, info) {
    info = info || {};
    rows = tree(rows);
    var t0 = rows.length ? rows[0].start : 0, end = Math.max.apply(null, rows.map(function (r) { return r.start + r.ms; }).concat([t0 + 1]));
    var dt = step(end - t0), span = Math.ceil((end - t0) / dt) * dt, ticks = [];
    for (var v = 0; v <= span + 0.5; v += dt) ticks.push(v);
    var long = rows.reduce(function (m, r) { return r.own > m ? r.own : m; }, 0), top = rows.filter(function (r) { return r.own === long && long > 0; })[0];
    var pct = function (x) { return (x / span * 100).toFixed(2) + "%"; };
    var grid = "background-image:" + ticks.map(function () { return "linear-gradient(var(--border-default), var(--border-default))"; }).join(",") + ";background-position:" + ticks.map(function (x) { return pct(x) + " 0"; }).join(",");
    var used = spent(rows.map(function (r) { return r.usage; }).concat([info.session])), llm = rows.filter(function (r) { return r.kind === "llm"; }).length, fails = rows.filter(function (r) { return r.state === "err"; }).length;
    var facts = [["Wall time", took(end - t0)], ["Tool calls", rows.filter(function (r) { return r.kind === "tool"; }).length], ["Stages", rows.filter(function (r) { return r.kind === "stage"; }).length], ["LLM calls", llm + (info.session ? 1 : 0)], ["Failures", fails], ["Tokens", used.total ? count(used.total) : "n/a"], ["Cost", used.cost ? "$" + used.cost.toFixed(3) : "n/a"], ["Resolution", info.resolution ? esc(info.resolution) : "n/a"]];
    var h = ['<header><div><b>Timeline</b><small>Every call of this question, nested under its caller</small></div><button aria-label="close">×</button></header>'];
    h.push('<dl class="at-tl-facts">' + facts.map(function (f) { return '<div class="' + (f[0] === "Failures" && f[1] ? "is-bad" : "") + '"><dt>' + f[0] + "</dt><dd>" + f[1] + "</dd></div>"; }).join("") + "</dl>");
    if (info.session && spent([info.session]).total) h.push('<p class="at-tl-session"><b>Claude session</b> ' + esc(tokens(info.session)) + (info.session.turns ? " · " + info.session.turns + " turns" : "") + "</p>");
    if (top) h.push('<p class="at-tl-session"><b>Slowest step</b> ' + esc(top.title) + " · " + took(long) + " of its own (" + Math.round(long / (end - t0) * 100) + "% of the run)</p>");
    if (!rows.length) { h.push('<p class="at-d-muted">No call in this run.</p>'); return h.join(""); }
    h.push('<div class="at-tl"><span></span><span class="at-tl-axis">' + ticks.map(function (x) { return '<em style="left:' + pct(x) + '">' + mark(x) + "</em>"; }).join("") + "</span>");
    rows.forEach(function (r) {
      var cls = "is-" + r.kind + (r.state === "err" ? " is-err" : r.state === "run" ? " is-run" : r.empty ? " is-empty" : "") + (r === top ? " is-long" : "");
      var tags = [r.kind === "llm" ? "LLM" + (r.usage && r.usage.model ? " · " + r.usage.model.replace(/^claude-/, "") : "") : r.kind].concat(r.state === "err" ? ["error"] : r.state === "run" ? ["running"] : r.empty ? ["no match"] : []).concat(r === top ? ["slowest"] : []);
      var meta = tags.concat(r.kids.length ? ["own " + took(Math.max(0, r.own || 0))] : []).join(" · ");
      var x0 = (r.start - t0) / span * 100, x1 = (r.start - t0 + r.ms) / span * 100, label = x1 <= 72 ? "left:" + (x1 + 1).toFixed(2) + "%" : x0 >= 22 ? "right:" + (100 - x0 + 1).toFixed(2) + "%" : "right:" + (100 - x1 + 1).toFixed(2) + "%", inside = x1 > 72 && x0 < 22;
      h.push('<button class="at-tl-name" data-card="' + esc(r.id) + '" style="--d:' + r.depth + '" title="' + esc(r.title + " · " + meta + (r.usage ? " · " + tokens(r.usage) : "")) + '"><span>' + esc(r.title) + '</span><small class="' + cls + '">' + esc(meta) + "</small>" + (r.usage ? '<small>' + esc(tokens(r.usage)) + "</small>" : "") + "</button>");
      h.push('<span class="at-tl-track" style="' + grid + '"><i class="' + cls + '" style="left:' + x0.toFixed(2) + "%;width:" + (x1 - x0).toFixed(2) + '%"></i><em class="' + (inside ? "is-in" : "") + '" style="' + label + '">' + took(r.ms) + "</em></span>");
    });
    h.push('</div><p class="at-tl-key"><span><i class="is-tool"></i>tool call</span><span><i class="is-stage"></i>stage</span><span><i class="is-llm"></i>LLM</span><span><i class="is-stage is-empty"></i>no match</span><span><i class="is-err"></i>error</span><span><i class="is-long"></i>slowest</span></p>');
    return h.join("");
  }
  return { esc: esc, took: took, count: count, spent: spent, tokens: tokens, hl: hl, pretty: pretty, clock: clock, line: line, timeline: timeline };
})();
