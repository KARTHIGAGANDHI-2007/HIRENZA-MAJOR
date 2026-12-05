/* Quiz and mock test engine: setup, timed test, navigation, review marks, submission and result dashboard. */
(async function () {
  'use strict';
  if (!CF.requireLogin()) return;
  var app = document.getElementById('app'), mock = CF.param('mock') === '1', subjects = [];
  try { subjects = await CF.api('/api/subjects'); } catch (e) { app.innerHTML = '<div class="container"><div class="alert err">' + CF.esc(e.message) + '</div></div>'; return; }
  var S = null, timerId = null;

  async function setup() {
    clearInterval(timerId);
    var pre = +CF.param('subject') || 0, subjOpts = '<option value="0"' + ((mock || !pre) && mock ? ' selected' : '') + '>All subjects (placement-style mock test)</option>' +
      subjects.map(function (s) { return '<option value="' + s.id + '"' + (!mock && s.id === pre ? ' selected' : '') + '>' + CF.esc(s.name) + '</option>'; }).join('');
    app.innerHTML = '<div class="container"><div class="page-title"><h1>' + (mock ? 'Mock Test' : 'Quizzes') + '</h1><p>Timed multiple-choice tests with automatic evaluation. Every attempt is saved.</p></div>' +
      '<div class="split"><div class="glass"><h3>Configure your test</h3><label>Subject</label><select id="qSubject">' + subjOpts + '</select>' +
      '<label>Difficulty</label><select id="qDiff">' + ['Mixed', 'Easy', 'Medium', 'Hard'].map(function (d) { return '<option>' + d + '</option>'; }).join('') + '</select>' +
      '<label>Number of questions</label><select id="qCount">' + [5, 10, 15, 20, 30].map(function (n) { return '<option' + (n === (mock ? 20 : 10) ? ' selected' : '') + '>' + n + '</option>'; }).join('') + '</select>' +
      '<label>Time limit (minutes)</label><input id="qMin" type="number" min="1" max="180" value="' + (mock ? 30 : 10) + '"><div id="qErr" class="field-error"></div><div class="actions-row"><button class="btn btn-red" id="qStart">Start test</button></div></div>' +
      '<div class="glass"><h3>Your recent attempts</h3><div id="hist" class="table-wrap"><p class="muted">Loading...</p></div></div></div></div>';
    document.getElementById('qStart').onclick = start;
    try {
      var h = await CF.api('/api/quiz/attempts');
      document.getElementById('hist').innerHTML = h.length ? '<table><tr><th>Test</th><th>Score</th><th>Date</th><th></th></tr>' + h.slice(0, 8).map(function (a) {
        return '<tr><td>' + CF.esc(a.title) + '</td><td>' + a.correct + '/' + a.total + ' (' + Math.round(a.percentage) + '%)</td><td>' + CF.fmtDate(a.createdAt) + '</td><td><button class="btn btn-ghost btn-sm" data-a="' + a.id + '">Review</button></td></tr>'; }).join('') + '</table>' : '<p class="muted">No attempts yet. Take your first test!</p>';
      document.getElementById('hist').onclick = async function (e) {
        var b = e.target.closest('button[data-a]'); if (!b) return;
        try { showResult(await CF.api('/api/quiz/attempts/' + b.dataset.a), true); } catch (er) { CF.toast(er.message, 'err'); }
      };
    } catch (e) { document.getElementById('hist').innerHTML = '<p class="muted">' + CF.esc(e.message) + '</p>'; }
  }

  async function start() {
    var sid = +document.getElementById('qSubject').value, diff = document.getElementById('qDiff').value, count = +document.getElementById('qCount').value, mins = +document.getElementById('qMin').value, err = document.getElementById('qErr');
    if (!(mins >= 1 && mins <= 180)) { err.textContent = 'Time limit must be 1 to 180 minutes'; return; }
    err.textContent = '';
    try {
      var qs = await CF.api('/api/quiz/questions?subjectId=' + sid + '&difficulty=' + diff + '&count=' + count);
      if (qs.length < count) CF.toast('Only ' + qs.length + ' questions are available for this selection.', '');
      var sub = subjects.find(function (s) { return s.id === sid; });
      S = { qs: qs, ans: qs.map(function () { return -1; }), marked: qs.map(function () { return false; }), i: 0, sid: sid, diff: diff, title: sid ? sub.name + ' Quiz' : 'Mock Test', t0: Date.now(), deadline: Date.now() + mins * 60000 };
      timerId = setInterval(tick, 500); render();
    } catch (e) { err.textContent = e.message; }
  }

  function tick() {
    var left = Math.round((S.deadline - Date.now()) / 1000), el = document.getElementById('timer');
    if (el) { el.textContent = CF.fmtTime(left); el.classList.toggle('low', left <= 60); }
    if (left <= 0) { clearInterval(timerId); CF.toast('Time is up. Submitting your test...', 'err'); submit(true); }
  }

  function render() {
    var q = S.qs[S.i], L = ['A', 'B', 'C', 'D'];
    app.innerHTML = '<div class="container"><div class="page-title" style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px"><h1 style="font-size:1.6rem">' + CF.esc(S.title) + '</h1><div class="timer" id="timer">--:--</div></div>' +
      '<div class="layout" style="grid-template-columns:1fr 300px"><div class="glass"><div class="kv" style="border:0"><span class="hint">Question ' + (S.i + 1) + ' of ' + S.qs.length + ' - ' + CF.esc(q.subject) + '</span><span class="badge ' + q.difficulty + '">' + q.difficulty + '</span></div>' +
      '<h2 style="font-size:1.25rem;margin:8px 0 14px">' + CF.esc(q.question) + '</h2>' + q.options.map(function (o, k) { return '<div class="quiz-opt' + (S.ans[S.i] === k ? ' sel' : '') + '" data-k="' + k + '"><b>' + L[k] + '</b><span>' + CF.esc(o) + '</span></div>'; }).join('') +
      '<div class="actions-row"><button class="btn btn-ghost" id="prev"' + (S.i === 0 ? ' disabled' : '') + '>&larr; Previous</button><button class="btn btn-ghost" id="next"' + (S.i === S.qs.length - 1 ? ' disabled' : '') + '>Next &rarr;</button>' +
      '<button class="btn btn-ghost" id="mark">' + (S.marked[S.i] ? '⚑ Unmark review' : '⚐ Mark for review') + '</button><button class="btn btn-ghost" id="clear">Clear answer</button></div></div>' +
      '<div class="glass"><h3>Questions</h3><div class="qnav" style="margin:12px 0">' + S.qs.map(function (x, k) { return '<button data-n="' + k + '" class="' + (S.marked[k] ? 'marked ' : S.ans[k] >= 0 ? 'answered ' : '') + (k === S.i ? 'current' : '') + '">' + (k + 1) + '</button>'; }).join('') + '</div>' +
      '<p class="hint">Green: answered. Yellow: marked for review.</p><button class="btn btn-red" style="width:100%;margin-top:14px" id="submit">Submit test</button></div></div></div>';
    tick();
    app.querySelectorAll('.quiz-opt').forEach(function (o) { o.onclick = function () { S.ans[S.i] = +o.dataset.k; render(); }; });
    app.querySelectorAll('.qnav button').forEach(function (b) { b.onclick = function () { S.i = +b.dataset.n; render(); }; });
    document.getElementById('prev').onclick = function () { S.i--; render(); };
    document.getElementById('next').onclick = function () { S.i++; render(); };
    document.getElementById('mark').onclick = function () { S.marked[S.i] = !S.marked[S.i]; render(); };
    document.getElementById('clear').onclick = function () { S.ans[S.i] = -1; render(); };
    document.getElementById('submit').onclick = function () {
      var un = S.ans.filter(function (a) { return a < 0; }).length, mk = S.marked.filter(Boolean).length;
      if (confirm('Submit now? ' + un + ' unanswered, ' + mk + ' marked for review.')) submit(false);
    };
  }

  async function submit(auto) {
    clearInterval(timerId);
    var body = { subjectId: S.sid, difficulty: S.diff, title: S.title, timeTakenSeconds: Math.min(Math.round((Date.now() - S.t0) / 1000), Math.round((S.deadline - S.t0) / 1000)),
      answers: S.qs.map(function (q, k) { return { questionId: q.id, selected: S.ans[k] }; }) };
    try { var r = await CF.api('/api/quiz/submit', { method: 'POST', body: body }); showResult(r, false); CF.rewards(r); if (r.percentage >= 80) CF.celebrate(); }
    catch (e) { CF.toast(e.message, 'err'); if (!auto) { timerId = setInterval(tick, 500); } }
  }

  function showResult(r, reviewOnly) {
    var L = ['A', 'B', 'C', 'D'], attempted = r.attempted != null ? r.attempted : r.review.filter(function (x) { return x.selected >= 0; }).length;
    var wrong = r.wrong != null ? r.wrong : attempted - r.correct, un = r.unanswered != null ? r.unanswered : r.total - attempted;
    var acc = r.accuracy != null ? r.accuracy : (attempted ? Math.round(r.correct * 1000 / attempted) / 10 : 0);
    app.innerHTML = '<div class="container"><div class="page-title"><h1>Result: ' + CF.esc(r.title) + '</h1><p>' + (r.percentage >= 80 ? 'Excellent work!' : r.percentage >= 50 ? 'Good effort. Review the explanations below.' : 'Keep practising. Study the topics below and try again.') + '</p></div>' +
      '<div class="cols"><div class="glass stat"><b>' + r.correct + ' / ' + r.total + '</b><span>Total marks</span></div><div class="glass stat"><b>' + r.percentage + '%</b><span>Percentage</span></div><div class="glass stat"><b>' + acc + '%</b><span>Accuracy (of attempted)</span></div><div class="glass stat"><b>' + CF.fmtTime(r.timeTaken) + '</b><span>Time taken</span></div></div>' +
      '<div class="split" style="margin-top:18px"><div class="glass"><h3>Breakdown</h3><div class="chart-box"><canvas id="resChart"></canvas></div></div><div class="glass"><h3>Summary</h3><div class="kv"><span>Correct</span><b>' + r.correct + '</b></div><div class="kv"><span>Wrong</span><b>' + wrong + '</b></div><div class="kv"><span>Unanswered</span><b>' + un + '</b></div><div class="kv"><span>Difficulty</span><b>' + CF.esc(r.difficulty) + '</b></div>' +
      '<div class="actions-row"><button class="btn btn-red" id="again">Take another test</button><a class="btn btn-ghost" href="dashboard.html">Go to dashboard</a></div></div></div><h2 style="margin:26px 0 8px">Answer review</h2>' +
      r.review.map(function (x, k) {
        return '<div class="glass" style="margin-bottom:14px"><div class="kv" style="border:0"><b>Q' + (k + 1) + '. ' + CF.esc(x.question) + '</b><span class="badge ' + (x.isCorrect ? 'done' : 'Hard') + '">' + (x.isCorrect ? 'Correct' : x.selected < 0 ? 'Unanswered' : 'Wrong') + '</span></div>' +
          x.options.map(function (o, j) { return '<div class="quiz-opt ' + (j === x.correctOption ? 'right' : j === x.selected ? 'wrong' : '') + '" style="cursor:default"><b>' + L[j] + '</b><span>' + CF.esc(o) + (j === x.correctOption ? ' (correct answer)' : '') + (j === x.selected && j !== x.correctOption ? ' (your answer)' : '') + '</span></div>'; }).join('') +
          '<p class="hint" style="margin-top:8px"><strong>Explanation:</strong> ' + CF.esc(x.explanation || 'No explanation provided.') + '</p><button class="btn btn-ghost btn-sm" data-ai="' + k + '">✨ Explain with AI</button></div>'; }).join('') + '</div>';
    document.getElementById('again').onclick = setup;
    app.querySelectorAll('[data-ai]').forEach(function (b) { b.onclick = function () { var x = r.review[+b.dataset.ai]; CF.askAI('Question: ' + x.question + '\nOptions: ' + x.options.join(' | ') + '\nCorrect answer: ' + x.options[x.correctOption] + '\nExplain why this is correct and the others are wrong.', 'explain-quiz'); }; });
    if (window.Chart) new Chart(document.getElementById('resChart'), { type: 'doughnut', data: { labels: ['Correct', 'Wrong', 'Unanswered'], datasets: [{ data: [r.correct, wrong, un], backgroundColor: ['#2ecc71', '#e5142b', '#6b6b78'], borderWidth: 0 }] }, options: { maintainAspectRatio: false, plugins: { legend: { labels: { color: '#ddd' } } } } });
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  setup();
})();
