/* Student dashboard: statistics, charts, challenges, leaderboard, badges, recommendations, PDF report. */
(async function () {
  'use strict';
  if (!CF.requireLogin()) return;
  var app = document.getElementById('app'), d;
  try { d = await CF.api('/api/dashboard'); } catch (e) { app.innerHTML = '<div class="container"><div class="alert err">' + CF.esc(e.message) + '</div></div>'; return; }
  var L = ['A', 'B', 'C', 'D'];
  function stat(v, l) { return '<div class="glass stat"><b>' + v + '</b><span>' + l + '</span></div>'; }
  function list(items, fn, empty) { return items.length ? items.map(fn).join('') : '<p class="muted">' + empty + '</p>'; }

  app.innerHTML = '<div class="container"><div class="page-title" style="display:flex;justify-content:space-between;flex-wrap:wrap;gap:12px;align-items:center"><div><h1>Welcome back, ' + CF.esc(d.name.split(' ')[0]) + '</h1><p>Level ' + d.level + ' - ' + d.xp + ' XP</p></div><div class="actions-row" style="margin:0"><button class="btn btn-ghost" id="pdfBtn">⬇ Download PDF report</button><a class="btn btn-red" href="quiz.html">Take a quiz</a></div></div>' +
    '<div class="glass" style="margin-bottom:18px"><div class="kv" style="border:0"><span>Progress to level ' + (d.level + 1) + '</span><span>' + d.levelProgress + ' / 100 XP</span></div><div class="progress"><i style="width:' + d.levelProgress + '%"></i></div></div>' +
    '<div class="cols">' + stat(d.quizzesAttempted, 'Quizzes attempted') + stat(d.averageScore + '%', 'Average score') + stat(d.codingSolved, 'Coding problems solved') + stat(d.learningHours + ' h', 'Learning hours (estimated)') + stat(d.completedTopics + '/' + d.totalTopics, 'Topics completed') + stat('🔥 ' + d.streak, 'Day streak (best ' + d.longestStreak + ')') + '</div>' +
    '<div class="split" style="margin-top:18px"><div class="glass"><h3>Quiz score trend</h3><div class="chart-box"><canvas id="cTrend"></canvas></div></div><div class="glass"><h3>Activity (last 7 days)</h3><div class="chart-box"><canvas id="cAct"></canvas></div></div></div>' +
    '<div class="split" style="margin-top:18px"><div class="glass"><h3>Subject performance</h3><div class="chart-box"><canvas id="cSub"></canvas></div></div><div class="glass"><h3>Strong and weak areas</h3><h4 style="margin-top:8px;color:#7dffb0">Strong subjects (75%+)</h4>' + list(d.strongSubjects, function (s) { return '<div class="kv"><span>' + CF.esc(s.subject) + '</span><b>' + s.average + '%</b></div>'; }, 'Take quizzes to find your strengths.') +
    '<h4 style="margin-top:14px;color:#ff8a96">Weak subjects (below 60%)</h4>' + list(d.weakSubjects, function (s) { return '<div class="kv"><span>' + CF.esc(s.subject) + '</span><b>' + s.average + '%</b></div>'; }, 'No weak subjects detected.') +
    '<h4 style="margin-top:14px;color:#ffd76a">Topics needing practice</h4>' + list(d.weakTopics, function (t) { return '<div class="kv"><span>' + CF.esc(t.subject) + ' / ' + CF.esc(t.topic) + '</span><b>' + t.accuracy + '%</b></div>'; }, 'Weak topics appear after you answer quiz questions.') + '</div></div>' +
    '<div class="row" id="rowRec"></div><div class="split" style="margin-top:8px"><div class="glass" id="challenges"><h3>Daily and weekly challenges</h3><div id="chBox"><p class="muted">Loading...</p></div></div><div class="glass" id="leaderboard"><h3>Leaderboard</h3><div id="lbBox"><p class="muted">Loading...</p></div></div></div>' +
    '<div class="split" style="margin-top:18px"><div class="glass"><h3>Achievement badges</h3><div class="cols" style="grid-template-columns:repeat(auto-fill,minmax(130px,1fr))">' + d.allBadges.map(function (b) { var got = d.badges.some(function (x) { return x.code === b.code; }); return '<div class="glass" style="text-align:center;padding:12px;' + (got ? 'border-color:var(--warn)' : 'opacity:.4') + '" title="' + CF.esc(b.description) + '"><div style="font-size:1.8rem">' + b.icon + '</div><div style="font-size:.8rem">' + CF.esc(b.name) + '</div></div>'; }).join('') + '</div></div>' +
    '<div class="glass"><h3>Recent activity</h3>' + list(d.recentActivity, function (a) { return '<div class="kv"><span>' + CF.esc(a.text) + '</span><span class="hint">' + CF.fmtDate(a.time) + '</span></div>'; }, 'No activity yet. Start a topic or a quiz.') + '</div></div>' +
    '<div class="glass" style="margin-top:18px"><h3>✨ AI study recommendation</h3><div id="aiRec"><button class="btn btn-ghost" id="aiRecBtn">Generate my personalised plan</button></div></div></div>';

  CF.row('rowRec', 'Recommended topics for you', d.recommendedTopics.map(CF.topicCard), 'subjects.html');

  if (window.Chart) {
    Chart.defaults.color = '#c9c9d2'; Chart.defaults.borderColor = 'rgba(255,255,255,.1)';
    var opts = { maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true } } };
    new Chart(document.getElementById('cTrend'), { type: 'line', data: { labels: d.charts.trendLabels, datasets: [{ data: d.charts.trendValues, borderColor: '#e5142b', backgroundColor: 'rgba(229,20,43,.2)', fill: true, tension: .3 }] }, options: Object.assign({}, opts, { scales: { y: { beginAtZero: true, max: 100 } } }) });
    new Chart(document.getElementById('cAct'), { type: 'bar', data: { labels: d.charts.activityLabels, datasets: [{ data: d.charts.activityCounts, backgroundColor: '#8b5cf6' }] }, options: opts });
    new Chart(document.getElementById('cSub'), { type: 'bar', data: { labels: d.subjectPerformance.map(function (s) { return s.subject; }), datasets: [{ data: d.subjectPerformance.map(function (s) { return s.average; }), backgroundColor: '#e5142b' }] }, options: Object.assign({}, opts, { indexAxis: 'y', scales: { x: { beginAtZero: true, max: 100 } } }) });
  } else document.querySelectorAll('.chart-box').forEach(function (b) { b.innerHTML = '<p class="muted">Charts need internet access to load Chart.js.</p>'; });

  document.getElementById('pdfBtn').onclick = async function () {
    try { var blob = await CF.api('/api/reports/performance', { blob: true }), a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'HIRENZA_Report.pdf'; a.click(); URL.revokeObjectURL(a.href); }
    catch (e) { CF.toast(e.message, 'err'); }
  };
  document.getElementById('aiRecBtn').onclick = async function () {
    this.disabled = true; var box = document.getElementById('aiRec'); box.innerHTML = '<p class="muted">Thinking...</p>';
    try { var r = await CF.api('/api/ai/recommendations'); box.innerHTML = '<div class="' + (r.configured ? '' : 'alert info') + '">' + CF.fmt(r.answer) + '</div>'; } catch (e) { box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  };

  async function loadChallenges() {
    var box = document.getElementById('chBox');
    try {
      var ch = await CF.api('/api/challenges');
      box.innerHTML = ch.map(function (c) {
        var body = '<div class="kv" style="border:0"><b>' + (c.type === 'WEEKLY' ? '🏆 Weekly: ' : c.type === 'APTITUDE' ? '🧮 ' : '⚡ Daily: ') + CF.esc(c.title) + '</b><span class="badge ' + (c.completed ? 'done' : '') + '">' + (c.completed ? 'Completed' : '+' + c.xpReward + ' XP') + '</span></div>';
        if (c.question) body += '<p>' + CF.esc(c.question) + '</p>' + c.options.map(function (o, k) { return '<div class="quiz-opt" data-c="' + c.id + '" data-k="' + k + '"><b>' + L[k] + '</b><span>' + CF.esc(o) + '</span></div>'; }).join('') + '<div class="hint" id="chRes' + c.id + '"></div>';
        else body += '<p class="hint">' + CF.esc((c.description || '').slice(0, 140)) + '</p><a class="btn btn-ghost btn-sm" href="coding.html?problem=' + c.problemId + '">Solve in playground</a>';
        return '<div style="padding:10px 0;border-bottom:1px dashed var(--line)">' + body + '</div>';
      }).join('') || '<p class="muted">No challenges available.</p>';
      box.querySelectorAll('.quiz-opt').forEach(function (o) {
        o.onclick = async function () {
          try {
            var r = await CF.api('/api/challenges/' + o.dataset.c + '/answer', { method: 'POST', body: { selected: +o.dataset.k } });
            document.getElementById('chRes' + o.dataset.c).innerHTML = (r.correct ? '✅ Correct! ' : '❌ Not quite. Correct answer: ' + L[r.correctOption] + '. ') + CF.esc(r.explanation || '');
            CF.rewards(r);
          } catch (e) { CF.toast(e.message, 'err'); }
        };
      });
    } catch (e) { box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }
  async function loadBoard() {
    try {
      var lb = await CF.api('/api/leaderboard'), me = CF.user();
      document.getElementById('lbBox').innerHTML = '<table><tr><th>#</th><th>Student</th><th>XP</th><th>Level</th></tr>' + lb.slice(0, 10).map(function (r) { return '<tr' + (me && r.name === me.name ? ' style="color:var(--red2)"' : '') + '><td>' + r.rank + '</td><td>' + CF.esc(r.name) + '</td><td>' + r.xp + '</td><td>' + r.level + '</td></tr>'; }).join('') + '</table>';
    } catch (e) { document.getElementById('lbBox').innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }
  loadChallenges(); loadBoard();
})();
