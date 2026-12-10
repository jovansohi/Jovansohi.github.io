/* Capstone page: interactive sit-to-stand demo (Figure 1), risk chart (Figure 8), roadmap (Figure 9). */
(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function rad(d) { return d * Math.PI / 180; }
  function el(tag, attrs, parent) {
    var n = document.createElementNS(NS, tag);
    if (attrs) { for (var k in attrs) { n.setAttribute(k, attrs[k]); } }
    if (parent) { parent.appendChild(n); }
    return n;
  }
  function f(v) { return v.toFixed(1); }
  function setLine(n, a, b) {
    n.setAttribute('x1', f(a.x)); n.setAttribute('y1', f(a.y));
    n.setAttribute('x2', f(b.x)); n.setAttribute('y2', f(b.y));
  }
  function along(p, ang, r) { return { x: p.x + r * Math.cos(ang), y: p.y + r * Math.sin(ang) }; }
  function lerp(a, b, s) { return { x: a.x + (b.x - a.x) * s, y: a.y + (b.y - a.y) * s }; }

  /* ---------------- Figure 1: sit-to-stand and squat with a goniometer ---------------- */
  function legDemo() {
    var svg = document.getElementById('leg');
    var slider = document.getElementById('rise');
    var riseLabel = document.getElementById('riseLabel');
    var playBtn = document.getElementById('play');
    var angleOut = document.getElementById('angle');
    var msg = document.getElementById('repMsg');
    if (!svg || !slider) { return; }
    var dots = Array.prototype.slice.call(document.querySelectorAll('#repDots li'));
    var modeBtns = Array.prototype.slice.call(document.querySelectorAll('.mode-btn'));

    var GROUND = 372;
    el('line', { x1: 24, y1: GROUND, x2: 420, y2: GROUND, 'class': 'ground' }, svg);
    // Wall and wall-braced chair (the sit-to-stand setup our scope assumes)
    var setup = el('g', { 'class': 'setup' }, svg);
    el('line', { x1: 52, y1: 150, x2: 52, y2: GROUND, 'class': 'wall' }, setup);
    for (var y = 158; y < GROUND - 8; y += 16) {
      el('line', { x1: 40, y1: y + 12, x2: 52, y2: y, 'class': 'hatch' }, setup);
    }
    el('line', { x1: 64, y1: 280, x2: 64, y2: 172, 'class': 'chair-leg' }, setup);
    el('rect', { x: 60, y: 276, width: 108, height: 9, rx: 3, 'class': 'chair' }, setup);
    el('line', { x1: 68, y1: 285, x2: 68, y2: GROUND, 'class': 'chair-leg' }, setup);
    el('line', { x1: 160, y1: 285, x2: 160, y2: GROUND, 'class': 'chair-leg' }, setup);

    // Game track: a star moves with the exercise
    var TX = 400, TY0 = 340, TY1 = 72;
    el('line', { x1: TX, y1: TY0, x2: TX, y2: TY1, 'class': 'track' }, svg);
    var trackFill = el('line', { x1: TX, y1: TY0, x2: TX, y2: TY0, 'class': 'track-fill' }, svg);
    var star = el('path', { 'class': 'star' }, svg);
    var tl = el('text', { x: TX, y: 56, 'text-anchor': 'middle', 'class': 'track-label' }, svg);
    tl.textContent = 'game';
    function starPath(cx, cy, R, r) {
      var d = '';
      for (var i = 0; i < 10; i++) {
        var a = -Math.PI / 2 + i * Math.PI / 5, rr = (i % 2) ? r : R;
        d += (i ? 'L' : 'M') + f(cx + rr * Math.cos(a)) + ' ' + f(cy + rr * Math.sin(a));
      }
      return d + 'Z';
    }

    // Child figure (side view, facing right)
    var thigh = el('line', { 'class': 'limb' }, svg);
    var shank = el('line', { 'class': 'limb' }, svg);
    var foot = el('line', { 'class': 'limb' }, svg);
    var trunkEdge = el('line', { 'class': 'trunk-edge' }, svg);
    var trunk = el('line', { 'class': 'trunk' }, svg);
    var head = el('circle', { r: 21, 'class': 'head' }, svg);
    var upperArm = el('line', { 'class': 'limb arm' }, svg);
    var foreArm = el('line', { 'class': 'limb arm' }, svg);

    // Goniometer at the knee
    var g = el('g', { 'class': 'gonio' }, svg);
    var protractor = el('path', { 'class': 'protractor' }, g);
    var ticks = el('path', { 'class': 'ticks' }, g);
    var armFixed = el('line', { 'class': 'g-arm' }, g);
    var armMoving = el('line', { 'class': 'g-arm' }, g);
    var ext = el('line', { 'class': 'g-ext' }, g);
    var wedge = el('path', { 'class': 'g-wedge' }, g);
    var arc = el('path', { 'class': 'g-arc' }, g);
    var pivot = el('circle', { r: 6, 'class': 'g-pivot' }, g);
    var label = el('text', { 'class': 'g-label', 'text-anchor': 'middle' }, g);

    var A = { x: 222, y: 356 };            // ankle stays planted
    var LS = 92, LT = 90, LK = 104;        // shank, thigh, trunk lengths
    var side = 1;
    var mode = 'sts';                      // 'sts' = sit-to-stand, 'squat'

    function smooth(t) { return t * t * (3 - 2 * t); }
    function pose(t) {
      var th, phi, psi, al;
      if (mode === 'sts') {
        th = 90 * (1 - smooth(t));                   // 90 seated, 0 standing
        phi = 14 * Math.sin(Math.PI * t);            // shank tilts forward mid-rise
        psi = 6 + 30 * Math.sin(Math.PI * t) - 6 * t; // trunk leans forward, then upright
        al = 16 + 0.95 * psi;
      } else {
        th = 90 * smooth(t);                         // 0 standing, 90 at full depth
        phi = 0.28 * th;                             // knees travel forward over the toes
        psi = 0.45 * th;                             // trunk leans to keep balance over the feet
        al = 15 + 0.75 * th;                         // arms reach forward
      }
      var K = { x: A.x + LS * Math.sin(rad(phi)), y: A.y - LS * Math.cos(rad(phi)) };
      var td = phi - th;
      var H = { x: K.x + LT * Math.sin(rad(td)), y: K.y - LT * Math.cos(rad(td)) };
      var S = { x: H.x + LK * Math.sin(rad(psi)), y: H.y - LK * Math.cos(rad(psi)) };
      var C = { x: S.x + 27 * Math.sin(rad(psi)), y: S.y - 27 * Math.cos(rad(psi)) };
      var sh = lerp(H, S, 0.86);
      var E = { x: sh.x + 44 * Math.sin(rad(al)), y: sh.y + 44 * Math.cos(rad(al)) };
      var W = { x: E.x + 40 * Math.sin(rad(al + 22)), y: E.y + 40 * Math.cos(rad(al + 22)) };
      return { th: th, K: K, H: H, S: S, C: C, sh: sh, E: E, W: W };
    }

    // One rule for both exercises: bending past 70 deg arms a rep, and getting
    // back to nearly straight (8 deg or less) counts it. The gap is hysteresis,
    // so a wobble at either end can't double-count.
    var COUNT_AT = 8, ARM_AT = 70;
    var armed = false, reps = 0, counting = false;

    function setReps(n) {
      reps = n;
      dots.forEach(function (li, i) { li.classList.toggle('done', i < n); });
    }
    function idleMsg() {
      return mode === 'sts' ? 'Stand all the way up to count a rep.' : 'Squat down until the star lights up, then stand back up.';
    }

    function update(t) {
      var p = pose(t);
      setLine(thigh, p.H, p.K);
      setLine(shank, p.K, A);
      setLine(foot, { x: A.x - 4, y: A.y + 7 }, { x: A.x + 40, y: A.y + 8 });
      setLine(trunkEdge, p.H, p.S);
      setLine(trunk, p.H, p.S);
      head.setAttribute('cx', f(p.C.x)); head.setAttribute('cy', f(p.C.y));
      setLine(upperArm, p.sh, p.E);
      setLine(foreArm, p.E, p.W);

      // Flexion is the angle between the thigh's line (extended past the knee) and the shank.
      var aExt = Math.atan2(p.K.y - p.H.y, p.K.x - p.H.x);
      var aSh = Math.atan2(A.y - p.K.y, A.x - p.K.x);
      var d = aSh - aExt;
      while (d > Math.PI) { d -= 2 * Math.PI; }
      while (d < -Math.PI) { d += 2 * Math.PI; }
      if (Math.abs(d) > 0.002) { side = d > 0 ? 1 : -1; }

      var R = 54;
      var p0 = along(p.K, aExt, R), p1 = along(p.K, aExt + side * Math.PI, R);
      protractor.setAttribute('d', 'M' + f(p.K.x) + ' ' + f(p.K.y) + 'L' + f(p0.x) + ' ' + f(p0.y) +
        'A' + R + ' ' + R + ' 0 0 ' + (side > 0 ? 1 : 0) + ' ' + f(p1.x) + ' ' + f(p1.y) + 'Z');
      var tk = '';
      for (var i = 0; i <= 18; i++) {
        var a = aExt + side * rad(i * 10);
        var a1 = along(p.K, a, R - (i % 3 === 0 ? 10 : 5)), a2 = along(p.K, a, R);
        tk += 'M' + f(a1.x) + ' ' + f(a1.y) + 'L' + f(a2.x) + ' ' + f(a2.y);
      }
      ticks.setAttribute('d', tk);
      setLine(armFixed, p.K, lerp(p.K, p.H, 0.8));
      setLine(armMoving, p.K, lerp(p.K, A, 0.8));
      setLine(ext, p.K, along(p.K, aExt, 72));
      var r = 34, q0 = along(p.K, aExt, r), q1 = along(p.K, aSh, r);
      var sweep = d > 0 ? 1 : 0;
      arc.setAttribute('d', 'M' + f(q0.x) + ' ' + f(q0.y) + 'A' + r + ' ' + r + ' 0 0 ' + sweep + ' ' + f(q1.x) + ' ' + f(q1.y));
      wedge.setAttribute('d', 'M' + f(p.K.x) + ' ' + f(p.K.y) + 'L' + f(q0.x) + ' ' + f(q0.y) + 'A' + r + ' ' + r + ' 0 0 ' + sweep + ' ' + f(q1.x) + ' ' + f(q1.y) + 'Z');
      pivot.setAttribute('cx', f(p.K.x)); pivot.setAttribute('cy', f(p.K.y));
      var lp = along(p.K, aExt + d / 2, 74);
      label.setAttribute('x', f(lp.x)); label.setAttribute('y', f(lp.y + 5));
      label.textContent = p.th >= 15 ? Math.round(p.th) + '°' : '';

      angleOut.textContent = Math.round(p.th) + '°';

      // Sit-to-stand: the star climbs as the child rises. Squat: it climbs with depth.
      var prog = mode === 'sts' ? (90 - p.th) / 90 : p.th / 90;
      prog = Math.max(0, Math.min(1, prog));
      var sy = TY0 - (TY0 - TY1) * prog;
      trackFill.setAttribute('y2', f(sy));
      star.setAttribute('d', starPath(TX, sy, 16, 7));

      if (!armed && p.th >= ARM_AT) {
        armed = true;
        if (counting && mode === 'squat') { msg.textContent = 'Deep enough. Stand back up to count the rep.'; }
        if (counting && mode === 'sts' && reps > 0 && reps < 10) { msg.textContent = 'Ready. Stand all the way up for rep ' + (reps + 1) + '.'; }
      } else if (armed && p.th <= COUNT_AT) {
        armed = false;
        if (counting) {
          var n = reps >= 10 ? 1 : reps + 1;
          setReps(n);
          msg.textContent = n === 10 ? 'Rep 10 counted. Set complete!' :
            'Rep ' + n + ' counted. ' + (mode === 'sts' ? 'Sit back down for the next one.' : 'Squat again for the next one.');
        }
      }
      // Sit-to-stand lights the star at the top; squat lights it once the squat is deep enough.
      star.classList.toggle('lit', mode === 'sts' ? (!armed && p.th <= COUNT_AT + 4) : armed);
    }

    var raf = null;
    function stop() { if (raf) { cancelAnimationFrame(raf); raf = null; } }
    function ease(x) { return x < 0.5 ? 2 * x * x : 1 - Math.pow(-2 * x + 2, 2) / 2; }
    function animateRep(onDone) {
      stop();
      var start = null, t0 = slider.value / 100;
      var UP = 1400, HOLD = 380, DOWN = 1300;
      function frame(now) {
        if (start === null) { start = now; }
        var e = now - start, t;
        if (e < UP) { t = t0 + (1 - t0) * ease(e / UP); }
        else if (e < UP + HOLD) { t = 1; }
        else if (e < UP + HOLD + DOWN) { t = 1 - ease((e - UP - HOLD) / DOWN); }
        else { slider.value = 0; update(0); raf = null; if (onDone) { onDone(); } return; }
        slider.value = Math.round(t * 100);
        update(t);
        raf = requestAnimationFrame(frame);
      }
      raf = requestAnimationFrame(frame);
    }

    function setMode(m) {
      stop();
      mode = m;
      modeBtns.forEach(function (b) { b.setAttribute('aria-pressed', b.getAttribute('data-mode') === m ? 'true' : 'false'); });
      setup.style.display = m === 'sts' ? '' : 'none';
      if (riseLabel) { riseLabel.textContent = m === 'sts' ? 'Drag to stand up' : 'Drag to squat down'; }
      armed = false; counting = true;
      setReps(0);
      slider.value = 0;
      update(0);
      msg.textContent = idleMsg();
    }
    modeBtns.forEach(function (b) {
      b.addEventListener('click', function () { setMode(b.getAttribute('data-mode')); });
    });

    slider.addEventListener('input', function () { stop(); counting = true; update(slider.value / 100); });
    playBtn.addEventListener('click', function () { counting = true; animateRep(); });

    update(0);
    if (!reduceMotion) {
      // One orchestrated moment on load: a demo sit-to-stand that doesn't count.
      setTimeout(function () {
        if (counting) { return; }
        animateRep(function () {
          if (!counting) { counting = true; msg.textContent = 'Your turn: drag the slider, play a rep, or switch to the squat.'; }
        });
      }, 700);
    } else {
      counting = true;
    }
  }

  /* ---------------- Figure 8: risk dumbbell ---------------- */
  function riskChart() {
    var host = document.getElementById('riskChart');
    if (!host) { return; }
    var data = [
      { id: 'A2', name: 'Sensor not accurate enough', b: 12, a: 4 },
      { id: 'C', name: 'Privacy and maintenance standards', b: 10, a: 5 },
      { id: 'F', name: 'Knowledge held by one person', b: 9, a: 2 },
      { id: 'B', name: 'Legal limits on testing', b: 8, a: 6 },
      { id: 'A', name: 'Complexity driving up cost', b: 6, a: 3 },
      { id: 'D', name: 'Integration across disciplines', b: 5, a: 2 },
      { id: 'E', name: 'Injury during testing', b: 4, a: 2 }
    ];
    function render(narrow) {
      host.innerHTML = '';
      // On phones each label sits above its row, so the text stays readable.
      var W = narrow ? 360 : 560, L = narrow ? 10 : 240, RM = narrow ? 22 : 26, TOP = 6;
      var ROW = narrow ? 50 : 34, BOTTOM = 30;
      var H = TOP + data.length * ROW + BOTTOM;
      function x(v) { return L + (W - L - RM) * v / 25; }
      var svg = el('svg', { viewBox: '0 0 ' + W + ' ' + H, 'class': 'risk-svg', role: 'img', 'aria-labelledby': 'riskTitle riskDesc' });
      var title = el('title', { id: 'riskTitle' }, svg);
      title.textContent = 'Risk scores before and after mitigation, out of 25';
      var desc = el('desc', { id: 'riskDesc' }, svg);
      desc.textContent = data.map(function (d) { return d.name + ': ' + d.b + ' before, ' + d.a + ' after'; }).join('; ') + '.';
      var axis = el('g', { 'class': 'axis' }, svg);
      for (var v = 0; v <= 25; v += 5) {
        el('line', { x1: x(v), x2: x(v), y1: TOP + (narrow ? 22 : 0), y2: H - BOTTOM + 4, 'class': 'gridline' }, axis);
        var t = el('text', { x: x(v), y: H - 9, 'text-anchor': 'middle' }, axis);
        t.textContent = v;
      }
      data.forEach(function (d, i) {
        var top = TOP + i * ROW;
        var y = narrow ? top + 34 : top + ROW / 2;
        var row = el('g', { 'class': 'risk-row', tabindex: '0' }, svg);
        var tt = el('title', null, row);
        tt.textContent = 'Risk ' + d.id + ', ' + d.name + ': ' + d.b + ' before mitigation, ' + d.a + ' after (out of 25)';
        el('rect', { x: 0, y: top, width: W, height: ROW, 'class': 'hit' }, row);
        var lab = el('text', narrow ? { x: L - 2, y: top + 16 } : { x: 0, y: y + 4.5 }, row);
        lab.textContent = d.name;
        el('line', { x1: x(d.a), x2: x(d.b), y1: y, y2: y, 'class': 'conn' }, row);
        el('circle', { cx: x(d.b), cy: y, r: 6.5, 'class': 'before' }, row);
        el('circle', { cx: x(d.a), cy: y, r: 7.5, 'class': 'after' }, row);
        var vb = el('text', { x: x(d.b) + 12, y: y + 4.5, 'class': 'val' }, row);
        vb.textContent = d.b;
        var va = el('text', { x: x(d.a) - 12, y: y + 4.5, 'text-anchor': 'end', 'class': 'val' }, row);
        va.textContent = d.a;
      });
      host.appendChild(svg);
    }
    var narrow = host.clientWidth < 520;
    render(narrow);
    window.addEventListener('resize', function () {
      var n = host.clientWidth < 520;
      if (n !== narrow) { narrow = n; render(n); }
    });
  }

  /* ---------------- Figure 9: roadmap ---------------- */
  function roadmap() {
    var host = document.getElementById('roadmap');
    if (!host) { return; }
    var start = Date.UTC(2026, 8, 1), end = Date.UTC(2027, 3, 16);
    function pct(y, m, d) { return ((Date.UTC(y, m - 1, d) - start) / (end - start)) * 100; }
    var phases = [
      { name: 'Define the project', s: [2026, 9, 7], e: [2026, 10, 16], st: 'done' },
      { name: 'Specifications', s: [2026, 10, 17], e: [2026, 11, 19], st: 'done' },
      { name: 'Design brief and presentation', s: [2026, 11, 5], e: [2026, 11, 26], st: 'done' },
      { name: 'Concept generation and selection', s: [2026, 11, 16], e: [2027, 1, 13], st: 'doing' },
      { name: 'Detailed design and prototype', s: [2027, 1, 15], e: [2027, 2, 24], st: 'planned' },
      { name: 'Iterate, test and validate', s: [2027, 2, 26], e: [2027, 3, 17], st: 'planned' },
      { name: 'Final report and showcase', s: [2027, 3, 8], e: [2027, 4, 9], st: 'planned' }
    ];
    var reviews = [
      { name: 'Client meeting 1: project scope, Oct 16', d: [2026, 10, 16] },
      { name: 'Client meeting 2: design specifications, Oct 30', d: [2026, 10, 30] },
      { name: 'Client meeting 3: critical design review, Jan 14', d: [2027, 1, 14] },
      { name: 'Client meeting 4: iteration plan, Feb 25', d: [2027, 2, 25] },
      { name: 'Client meeting 5: final design review, Mar 18', d: [2027, 3, 18] },
      { name: 'Capstone showcase, Apr 3', d: [2027, 4, 3] }
    ];
    var months = [['Sep', 2026, 9], ['Oct', 2026, 10], ['Nov', 2026, 11], ['Dec', 2026, 12], ['Jan', 2027, 1], ['Feb', 2027, 2], ['Mar', 2027, 3], ['Apr', 2027, 4]];
    var status = { done: 'done', doing: 'in progress', planned: 'planned' };
    var html = '<div class="rm-row rm-head" aria-hidden="true"><span></span><div class="rm-track rm-months">' +
      months.map(function (m) { return '<span style="left:' + pct(m[1], m[2], 1).toFixed(2) + '%">' + m[0] + '</span>'; }).join('') +
      '</div></div>';
    phases.forEach(function (p) {
      var l = pct(p.s[0], p.s[1], p.s[2]), r = pct(p.e[0], p.e[1], p.e[2]);
      html += '<div class="rm-row"><span class="rm-label">' + p.name + '</span><div class="rm-track">' +
        '<span class="rm-bar ' + p.st + '" style="left:' + l.toFixed(2) + '%;width:' + Math.max(r - l, 1.2).toFixed(2) + '%" title="' + p.name + ': ' + status[p.st] + '"></span>' +
        '<span class="sr-only">' + status[p.st] + '</span></div></div>';
    });
    html += '<div class="rm-row"><span class="rm-label">Client reviews and showcase</span><div class="rm-track">' +
      reviews.map(function (r) { return '<span class="rm-mile" style="left:' + pct(r.d[0], r.d[1], r.d[2]).toFixed(2) + '%" title="' + r.name + '"></span>'; }).join('') +
      '<span class="sr-only">' + reviews.map(function (r) { return r.name; }).join('; ') + '</span></div></div>';
    html += '<div class="rm-today" style="--x:' + pct(2026, 12, 9).toFixed(2) + '" aria-hidden="true"><span>Dec 9</span></div>';
    host.innerHTML = html;
  }

  legDemo();
  riskChart();
  roadmap();
})();
