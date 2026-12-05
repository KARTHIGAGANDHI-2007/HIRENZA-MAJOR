/* AI Tutor page: ask questions in several modes and generate practice quizzes with AI. */
(function () {
  'use strict';
  var app = document.getElementById('app'), L = ['A', 'B', 'C', 'D'];
  var MODES = [['tutor', 'Explain from zero'], ['explain-code', 'Explain code'], ['explain-error', 'Explain error'], ['hint', 'Hint only'], ['practice', 'Practice questions'], ['example', 'Simple examples']];
  app.innerHTML = '<div class="container"><div class="page-title"><h1>AI Tutor</h1><p>Ask any programming or placement question. Answers come from Gemini through the HIRENZA server; your API key is never exposed to the browser.</p></div><div id="aiStatus"></div>' +
    '<div class="split"><div class="glass"><h3>Ask the tutor</h3><div class="tabs" id="mtabs">' + MODES.map(function (m, i) { return '<button class="tab' + (i ? '' : ' active') + '" data-m="' + m[0] + '">' + m[1] + '</button>'; }).join('') + '</div><textarea id="tp" rows="4" placeholder="e.g. Explain recursion from zero"></textarea><label>Code (optional)</label><textarea id="tc" rows="6" style="font-family:Consolas,monospace"></textarea><div class="actions-row"><button class="btn btn-red" id="tAsk">Ask</button></div><div id="tOut"></div></div>' +
    '<div class="glass"><h3>AI quiz generator</h3><label>Topic</label><input id="gTopic" maxlength="200" placeholder="e.g. SQL joins"><label>Difficulty</label><select id="gDiff"><option>Easy</option><option selected>Medium</option><option>Hard</option></select><label>Questions</label><select id="gCount">' + [3, 5, 8, 10].map(function (n) { return '<option' + (n === 5 ? ' selected' : '') + '>' + n + '</option>'; }).join('') + '</select><div class="actions-row"><button class="btn btn-red" id="gGo">Generate quiz</button></div><p class="hint">AI-generated questions can contain mistakes. Cross-check important facts with the lessons.</p><div id="gOut"></div></div></div></div>';
  var mode = 'tutor';
  document.getElementById('mtabs').onclick = function (e) { var b = e.target.closest('.tab'); if (!b) return; mode = b.dataset.m; document.querySelectorAll('#mtabs .tab').forEach(function (x) { x.classList.toggle('active', x === b); }); };
  if (CF.token()) CF.api('/api/ai/status').then(function (s) { if (!s.configured) document.getElementById('aiStatus').innerHTML = '<div class="alert info">The AI features are not configured on this server (GEMINI_API_KEY is empty). Lessons, quizzes, coding and the dashboard still work.</div>'; }).catch(function () { });
  else document.getElementById('aiStatus').innerHTML = '<div class="alert info">Please <a href="login.html?next=tutor.html" style="text-decoration:underline">log in</a> to use the AI Tutor.</div>';

  document.getElementById('tAsk').onclick = async function () {
    if (!CF.requireLogin()) return;
    var p = document.getElementById('tp').value.trim(), out = document.getElementById('tOut'); if (!p) { out.innerHTML = '<div class="alert err">Type a question first.</div>'; return; }
    this.disabled = true; out.innerHTML = '<p class="muted">Thinking...</p>';
    try { var r = await CF.api('/api/ai/ask', { method: 'POST', body: { mode: mode, prompt: p, code: document.getElementById('tc').value } }); out.innerHTML = '<div class="ai-answer" style="max-height:none">' + CF.fmt(r.answer) + '</div>'; } catch (e) { out.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
    this.disabled = false;
  };
  document.getElementById('gGo').onclick = async function () {
    if (!CF.requireLogin()) return;
    var t = document.getElementById('gTopic').value.trim(), out = document.getElementById('gOut'); if (!t) { out.innerHTML = '<div class="alert err">Enter a topic.</div>'; return; }
    this.disabled = true; out.innerHTML = '<p class="muted">Generating...</p>';
    try {
      var r = await CF.api('/api/ai/generate-quiz', { method: 'POST', body: { topic: t, difficulty: document.getElementById('gDiff').value, count: +document.getElementById('gCount').value } });
      if (!r.configured) { out.innerHTML = '<div class="alert info">' + CF.esc(r.answer) + '</div>'; }
      else {
        out.innerHTML = r.questions.map(function (q, i) { return '<div style="margin-top:14px"><b>Q' + (i + 1) + '. ' + CF.esc(q.question) + '</b>' + q.options.map(function (o, k) { return '<div class="quiz-opt" data-q="' + i + '" data-k="' + k + '"><b>' + L[k] + '</b><span>' + CF.esc(o) + '</span></div>'; }).join('') + '<div class="hint" id="gx' + i + '"></div></div>'; }).join('');
        out.querySelectorAll('.quiz-opt').forEach(function (o) {
          o.onclick = function () {
            var i = +o.dataset.q, q = r.questions[i], k = +o.dataset.k;
            out.querySelectorAll('.quiz-opt[data-q="' + i + '"]').forEach(function (x) { var j = +x.dataset.k; x.classList.toggle('right', j === q.answer); x.classList.toggle('wrong', j === k && k !== q.answer); });
            document.getElementById('gx' + i).textContent = (k === q.answer ? 'Correct. ' : 'Incorrect. ') + (q.explanation || '');
          };
        });
      }
    } catch (e) { out.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
    this.disabled = false;
  };
})();
