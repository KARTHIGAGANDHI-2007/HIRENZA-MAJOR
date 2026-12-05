 
/* HIRENZA core: API client, auth helpers, navigation, animations, AI widget, rendering helpers. */
(function () {
  'use strict';

  var API_BASE = (location.protocol === 'file:' || ['5500', '5501', '5173', '3000'].indexOf(location.port) >= 0)
    ? 'http://localhost:8080'
    : '';

  var CF = window.CF = {};

  // ---------- Authentication ----------
  CF.token = function () {
    return localStorage.getItem('cf_token');
  };

  CF.user = function () {
    try {
      return JSON.parse(localStorage.getItem('cf_user') || 'null');
    } catch (e) {
      return null;
    }
  };

  CF.setAuth = function (t, u) {
    localStorage.setItem('cf_token', t);
    localStorage.setItem('cf_user', JSON.stringify(u));
  };

  CF.clearAuth = function () {
    localStorage.removeItem('cf_token');
    localStorage.removeItem('cf_user');
  };

  CF.logout = async function () {
    try {
      await CF.api('/api/auth/logout', { method: 'POST' });
    } catch (e) {
      // Ignore logout API errors.
    }

    CF.clearAuth();
    location.href = 'index.html';
  };

  // ---------- API ----------
  CF.api = async function (path, opts) {
    opts = opts || {};

    var headers = { 'Content-Type': 'application/json' };

    if (CF.token()) {
      headers.Authorization = 'Bearer ' + CF.token();
    }

    var res;

    try {
      res = await fetch(API_BASE + path, {
        method: opts.method || 'GET',
        headers: headers,
        body: opts.body ? JSON.stringify(opts.body) : undefined
      });
    } catch (e) {
      throw new Error(
        'Cannot reach the server. Make sure the backend is running (http://localhost:8080).'
      );
    }

    if (opts.blob && res.ok) {
      return res.blob();
    }

    var data = null;

    try {
      data = await res.json();
    } catch (e) {
      // Response has no JSON body.
    }

    if (!res.ok) {
      if (res.status === 401 && CF.token()) {
        CF.clearAuth();
      }

      var err = new Error(
        (data && data.error) || ('Request failed (' + res.status + ')')
      );

      err.status = res.status;
      err.data = data;
      throw err;
    }

    return data;
  };

  // ---------- Helpers ----------
  CF.esc = function (s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return {
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&#39;'
      }[c];
    });
  };

  CF.fmt = function (text) {
    var blocks = [];

    var s = CF.esc(text).replace(
      /```[a-zA-Z]*\n?([\s\S]*?)```/g,
      function (m, c) {
        blocks.push(
          '<pre><code>' + c.replace(/\n$/, '') + '</code></pre>'
        );
        return '\u0000' + (blocks.length - 1) + '\u0000';
      }
    );

    s = s
      .replace(/`([^`\n]+)`/g, '<code>$1</code>')
      .replace(/\*\*([^*\n]+)\*\*/g, '<strong>$1</strong>');

    var html = s.split(/\n{2,}/).map(function (p) {
      return '<p>' + p.trim().replace(/\n/g, '<br>') + '</p>';
    }).join('');

    return html.replace(
      /<p>\u0000(\d+)\u0000<\/p>|\u0000(\d+)\u0000/g,
      function (m, a, b) {
        return blocks[+(a || b)];
      }
    );
  };

  // ---------- Notifications ----------
  CF.toast = function (msg, type) {
    var box = document.querySelector('.toasts');

    if (!box) {
      box = document.createElement('div');
      box.className = 'toasts';
      document.body.appendChild(box);
    }

    var t = document.createElement('div');
    t.className = 'toast ' + (type || '');
    t.textContent = msg;
    box.appendChild(t);

    setTimeout(function () {
      t.remove();
    }, 4200);
  };

  CF.requireLogin = function () {
    if (!CF.token()) {
      location.href = 'login.html?next=' +
        encodeURIComponent(location.pathname.split('/').pop() + location.search);

      return false;
    }

    return true;
  };

  // ---------- Celebration animation ----------
  CF.celebrate = function () {
    if (matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return;
    }

    var c = document.createElement('canvas');
    c.className = 'confetti';
    c.width = innerWidth;
    c.height = innerHeight;
    document.body.appendChild(c);

    var ctx = c.getContext('2d');
    var colors = ['#e5142b', '#8b5cf6', '#f5b301', '#2ecc71', '#fff'];

    var ps = Array.from({ length: 140 }, function () {
      return {
        x: Math.random() * c.width,
        y: -20 - Math.random() * c.height / 2,
        r: 4 + Math.random() * 5,
        vy: 2 + Math.random() * 4,
        vx: -2 + Math.random() * 4,
        col: colors[Math.floor(Math.random() * colors.length)]
      };
    });

    var frames = 0;

    (function tick() {
      ctx.clearRect(0, 0, c.width, c.height);

      ps.forEach(function (p) {
        p.x += p.vx;
        p.y += p.vy;

        ctx.fillStyle = p.col;
        ctx.fillRect(p.x, p.y, p.r, p.r * 1.6);
      });

      if (++frames < 170) {
        requestAnimationFrame(tick);
      } else {
        c.remove();
      }
    })();
  };

  // ---------- Rewards ----------
  CF.rewards = function (res) {
    if (!res) return;

    if (res.xpEarned) {
      CF.toast('+' + res.xpEarned + ' XP earned', 'ok');
    }

    if (res.newBadges && res.newBadges.length) {
      CF.toast('Badge unlocked: ' + res.newBadges.join(', '), 'gold');
      CF.celebrate();
    }
  };

  // ---------- Formatting ----------
  CF.hue = function (s) {
    var h = 0;

    String(s).split('').forEach(function (c) {
      h = (h * 31 + c.charCodeAt(0)) % 360;
    });

    return h;
  };

  CF.fmtTime = function (sec) {
    sec = Math.max(0, Math.round(sec));

    var m = Math.floor(sec / 60);
    var s = sec % 60;

    return m + ':' + (s < 10 ? '0' : '') + s;
  };

  CF.fmtDate = function (iso) {
    try {
      return new Date(iso).toLocaleString([], {
        dateStyle: 'medium',
        timeStyle: 'short'
      });
    } catch (e) {
      return iso;
    }
  };

  CF.param = function (name) {
    return new URLSearchParams(location.search).get(name);
  };

  // ---------- Horizontal content row ----------
  CF.row = function (el, title, cards, moreHref, moreLabel) {
    if (typeof el === 'string') {
      el = document.getElementById(el);
    }

    if (!el) return;

    el.className = 'row';

    el.innerHTML =
      '<div class="row-head"><h2>' + title + '</h2>' +
      (moreHref
        ? '<a href="' + moreHref + '">' + (moreLabel || 'See all') + ' &rsaquo;</a>'
        : '') +
      '</div>' +
      '<div class="row-wrap">' +
      '<button class="arrow left" aria-label="Scroll left">&lsaquo;</button>' +
      '<div class="scroller">' +
      (cards.length
        ? cards.join('')
        : '<div class="empty">Nothing here yet.</div>') +
      '</div>' +
      '<button class="arrow right" aria-label="Scroll right">&rsaquo;</button>' +
      '</div>';

    var sc = el.querySelector('.scroller');

    el.querySelector('.left').onclick = function () {
      sc.scrollBy({ left: -600, behavior: 'smooth' });
    };

    el.querySelector('.right').onclick = function () {
      sc.scrollBy({ left: 600, behavior: 'smooth' });
    };
  };

  // ---------- Cards ----------
  CF.card = function (o) {
    var h = CF.hue(o.hueKey || o.title);

    return '<a class="card" href="' + o.href + '">' +
      '<div class="thumb" style="background:linear-gradient(135deg,hsl(' +
      h + ',70%,28%),hsl(' + ((h + 60) % 360) + ',70%,16%))">' +
      (o.icon || '📘') +
      '</div>' +
      '<div class="body">' +
      '<h3>' + CF.esc(o.title) + '</h3>' +
      (o.text ? '<p>' + CF.esc(o.text) + '</p>' : '') +
      '<div class="meta">' +
      (o.badges || []).map(function (b) {
        return '<span class="badge ' + CF.esc(b) + '">' +
          CF.esc(b) + '</span>';
      }).join('') +
      '</div></div></a>';
  };

  CF.topicCard = function (t) {
    return CF.card({
      href: 'subject.html?slug=' + t.subjectSlug + '&topic=' + t.id,
      icon: t.icon,
      title: t.title,
      text: t.subjectName,
      badges: [t.level].concat(t.completed ? ['done'] : []),
      hueKey: t.subjectName
    });
  };

  // ---------- Navigation ----------
  function buildNav() {
    var el = document.getElementById('nav');

    if (!el) return;

    var u = CF.user();
    var here = location.pathname.split('/').pop() || 'index.html';

    var links = [
      ['index.html', 'Home'],
      ['subjects.html', 'Explore Subjects'],
      ['coding.html', 'Coding'],
      ['aptitude.html', 'Aptitude'],
      ['quiz.html?mock=1', 'Mock Tests'],
      ['placement.html', 'Placement'],
      ['interview.html', 'Interview'],
      ['tutor.html', 'AI Tutor']
    ];

    if (u) {
      links.push(['myspace.html', 'My Space']);
    }

    var navHtml = links.map(function (l) {
      return '<a href="' + l[0] + '" class="' +
        (l[0].split('?')[0] === here ? 'active' : '') +
        '">' + l[1] + '</a>';
    }).join('');

    var auth = u
      ? '<a class="btn btn-ghost btn-sm" href="dashboard.html">Dashboard</a>' +
        (u.role === 'ADMIN'
          ? '<a class="btn btn-ghost btn-sm" href="admin.html">Admin</a>'
          : '') +
        '<span class="muted hide-sm">' +
        CF.esc(u.name.split(' ')[0]) +
        '</span>' +
        '<button class="btn btn-red btn-sm" id="logoutBtn">Logout</button>'
      : '<a class="btn btn-ghost btn-sm" href="login.html">Login</a>' +
        '<a class="btn btn-red btn-sm" href="register.html">Sign up</a>';

    el.innerHTML =
      '<nav class="nav">' +
      '<a class="logo" href="index.html">' +
      '<img src="assets/logo.svg" alt="">HIRENZA</a>' +
      '<div class="nav-links" id="navLinks">' + navHtml + '</div>' +
      '<div class="nav-auth">' + auth + '</div>' +
      '<button class="burger" id="burger" aria-label="Menu">&#9776;</button>' +
      '</nav>';

    document.getElementById('burger').onclick = function () {
      document.getElementById('navLinks').classList.toggle('open');
    };

    var lo = document.getElementById('logoutBtn');

    if (lo) {
      lo.onclick = CF.logout;
    }
  }

  // ---------- Background bubbles and particles ----------
  function buildBackground() {
    var b = document.querySelector('.bubbles');

    if (!b) return;

    for (var i = 0; i < 9; i++) {
      var s = document.createElement('span');
      var bubbleSize = 160 + Math.random() * 260;

      s.className = i % 2 ? 'r' : 'p';

      s.style.cssText =
        'width:' + bubbleSize +
        'px;height:' + bubbleSize +
        'px;left:' + Math.random() * 100 +
        '%;top:' + Math.random() * 100 +
        '%;animation-delay:-' + Math.random() * 20 +
        's;animation-duration:' + (18 + Math.random() * 14) + 's';

      b.appendChild(s);
    }

    var cv = document.getElementById('particles');

    if (!cv || matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return;
    }

    var ctx = cv.getContext('2d');
    var pts = [];

    function size() {
      cv.width = innerWidth;
      cv.height = innerHeight;
    }

    size();
    addEventListener('resize', size);

    for (var k = 0; k < 55; k++) {
      pts.push({
        x: Math.random() * innerWidth,
        y: Math.random() * innerHeight,
        r: Math.random() * 2 + .4,
        vy: -(.12 + Math.random() * .35),
        vx: (Math.random() - .5) * .2,
        a: .2 + Math.random() * .5
      });
    }

    (function loop() {
      ctx.clearRect(0, 0, cv.width, cv.height);

      pts.forEach(function (p) {
        p.y += p.vy;
        p.x += p.vx;

        if (p.y < -5) {
          p.y = cv.height + 5;
          p.x = Math.random() * cv.width;
        }

        ctx.beginPath();
        ctx.fillStyle = 'rgba(255,255,255,' + p.a + ')';
        ctx.arc(p.x, p.y, p.r, 0, 6.283);
        ctx.fill();
      });

      requestAnimationFrame(loop);
    })();
  }

  // ---------- Floating AI tutor ----------
  var MODES = [
    ['tutor', 'Explain a concept from zero'],
    ['explain-code', 'Explain code line by line'],
    ['explain-error', 'Explain an error'],
    ['hint', 'Give me a hint'],
    ['practice', 'Generate practice questions'],
    ['example', 'Give simple examples']
  ];

  function buildAi() {
    var fab = document.createElement('button');
    fab.className = 'ai-fab';
    fab.title = 'AI Tutor';
    fab.setAttribute('aria-label', 'Open AI Tutor');
    fab.innerHTML = '✨';

    var p = document.createElement('div');
    p.className = 'ai-panel';

    p.innerHTML =
      '<header>✨ AI Tutor</header>' +
      '<div class="ai-body">' +
      '<select id="aiMode">' +
      MODES.map(function (m) {
        return '<option value="' + m[0] + '">' + m[1] + '</option>';
      }).join('') +
      '</select>' +
      '<textarea id="aiPrompt" rows="3" placeholder="Ask anything about programming, aptitude or interviews..."></textarea>' +
      '<textarea id="aiCode" rows="4" placeholder="Paste code here (optional)" style="font-family:Consolas,monospace"></textarea>' +
      '<button class="btn btn-red" id="aiSend">Ask</button>' +
      '<div id="aiOut"></div>' +
      '</div>';

    document.body.appendChild(fab);
    document.body.appendChild(p);

    fab.onclick = function () {
      p.classList.toggle('open');
    };

    document.getElementById('aiSend').onclick = async function () {
      var out = document.getElementById('aiOut');
      var btn = this;
      var prompt = document.getElementById('aiPrompt').value.trim();

      if (!CF.token()) {
        out.innerHTML =
          '<div class="alert info">Please <a href="login.html" style="text-decoration:underline">log in</a> to use the AI Tutor.</div>';
        return;
      }

      if (!prompt) {
        out.innerHTML =
          '<div class="alert err">Type a question first.</div>';
        return;
      }

      btn.disabled = true;
      out.innerHTML = '<p class="muted">Thinking...</p>';

      try {
        var r = await CF.api('/api/ai/ask', {
          method: 'POST',
          body: {
            mode: document.getElementById('aiMode').value,
            prompt: prompt,
            code: document.getElementById('aiCode').value
          }
        });

        out.innerHTML =
          '<div class="ai-answer' +
          (r.configured ? '' : ' alert info') +
          '">' + CF.fmt(r.answer) + '</div>';

      } catch (e) {
        out.innerHTML =
          '<div class="alert err">' + CF.esc(e.message) + '</div>';
      }

      btn.disabled = false;
    };
  }

  // ---------- Prefilled AI tutor ----------
  CF.askAI = function (prompt, mode, code) {
    var panel = document.querySelector('.ai-panel');

    if (!panel) return;

    panel.classList.add('open');

    document.getElementById('aiPrompt').value = prompt || '';
    document.getElementById('aiMode').value = mode || 'tutor';
    document.getElementById('aiCode').value = code || '';
  };

  // ---------- Initialize ----------
  CF.init = function () {
    buildNav();
    buildBackground();
    buildAi();

    var l = document.getElementById('loader');

    if (l) {
      setTimeout(function () {
        l.classList.add('hide');
      }, 350);
    }
  };

  document.addEventListener('DOMContentLoaded', CF.init);

})();
