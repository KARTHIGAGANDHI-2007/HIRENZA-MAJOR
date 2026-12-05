/* Interview practice: question bank with sample answers, answer submission and AI feedback, mock mode. */
(function () {
  'use strict';
  var CATS = ['Technical', 'HR', 'Java', 'SQL', 'Aptitude', 'Common'], app = document.getElementById('app'), cat = CATS.indexOf(CF.param('cat')) >= 0 ? CF.param('cat') : 'Technical', qs = [];
  app.innerHTML = '<div class="container"><div class="page-title"><h1>Interview Practice</h1><p>Study sample answers, then write your own answer and get AI feedback and improvement suggestions.</p></div><div class="tabs" id="tabs">' + CATS.map(function (c) { return '<button class="tab" data-c="' + c + '">' + c + '</button>'; }).join('') + '</div>' +
    '<div class="actions-row"><button class="btn btn-red" id="mockBtn">🎤 Start mock interview (5 random questions)</button></div><div id="list"></div></div>';
  var list = document.getElementById('list');

  function card(q, i, mock) {
    return '<div class="glass" style="margin-bottom:14px"><span class="badge">' + CF.esc(q.category) + '</span><h3 style="margin:8px 0">' + (mock ? 'Question ' + (i + 1) + ': ' : '') + CF.esc(q.question) + '</h3>' +
      '<textarea rows="3" id="ans' + q.id + '" placeholder="Write your answer here..."></textarea><div class="actions-row"><button class="btn btn-red btn-sm" data-fb="' + q.id + '">Get AI feedback</button><button class="btn btn-ghost btn-sm" data-sa="' + q.id + '">' + (mock ? 'Show sample answer' : 'Show sample answer') + '</button></div>' +
      '<div id="sa' + q.id + '" style="display:none" class="alert info"><strong>Sample answer:</strong><br>' + CF.esc(q.sampleAnswer || '') + '</div><div id="fb' + q.id + '"></div></div>';
  }
  function wire() {
    list.querySelectorAll('[data-sa]').forEach(function (b) { b.onclick = function () { var e = document.getElementById('sa' + b.dataset.sa); e.style.display = e.style.display === 'none' ? 'block' : 'none'; }; });
    list.querySelectorAll('[data-fb]').forEach(function (b) {
      b.onclick = async function () {
        if (!CF.requireLogin()) return;
        var id = +b.dataset.fb, q = qs.find(function (x) { return x.id === id; }), ans = document.getElementById('ans' + id).value.trim(), out = document.getElementById('fb' + id);
        if (!ans) { out.innerHTML = '<div class="alert err">Write your answer first.</div>'; return; }
        b.disabled = true; out.innerHTML = '<p class="muted">Evaluating...</p>';
        try { var r = await CF.api('/api/interview/feedback', { method: 'POST', body: { question: q.question, answer: ans, category: q.category } }); out.innerHTML = '<div class="alert ' + (r.configured ? 'ok' : 'info') + '">' + CF.fmt(r.answer) + '</div>'; }
        catch (e) { out.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
        b.disabled = false;
      };
    });
  }
  async function load(c, mock) {
    cat = c; document.querySelectorAll('#tabs .tab').forEach(function (b) { b.classList.toggle('active', b.dataset.c === c); });
    list.innerHTML = '<p class="muted">Loading...</p>';
    try {
      qs = await CF.api('/api/interview?category=' + encodeURIComponent(c));
      var show = mock ? qs.slice().sort(function () { return Math.random() - .5; }).slice(0, 5) : qs;
      list.innerHTML = show.length ? show.map(function (q, i) { return card(q, i, mock); }).join('') : '<div class="empty">No questions in this category yet.</div>'; wire();
    } catch (e) { list.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }
  document.getElementById('tabs').addEventListener('click', function (e) { var b = e.target.closest('.tab'); if (b) load(b.dataset.c, false); });
  document.getElementById('mockBtn').onclick = function () { load(cat, true); };
  load(cat, false);
})();
