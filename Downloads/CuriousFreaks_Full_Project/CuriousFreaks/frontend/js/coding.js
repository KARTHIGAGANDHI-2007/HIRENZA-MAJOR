/* Coding playground: editor, run, reset, problems with hidden test cases, submissions. */
(async function () {
  'use strict';
  var TEMPLATES = {
    java: 'import java.util.*;\n\npublic class Main {\n    public static void main(String[] args) {\n        Scanner sc = new Scanner(System.in);\n        System.out.println("Hello, HIRENZA!");\n    }\n}\n',
    python: 'name = input()\nprint("Hello,", name)\n',
    c: '#include <stdio.h>\n\nint main() {\n    printf("Hello, HIRENZA!\\n");\n    return 0;\n}\n',
    cpp: '#include <iostream>\nusing namespace std;\n\nint main() {\n    cout << "Hello, HIRENZA!" << endl;\n    return 0;\n}\n'
  };
  var LABEL = { java: 'Java', python: 'Python', c: 'C', cpp: 'C++' };
  var app = document.getElementById('app'), problems = [], current = null, avail = null;
  try { problems = await CF.api('/api/coding/problems'); } catch (e) { app.innerHTML = '<div class="container"><div class="alert err">' + CF.esc(e.message) + '</div></div>'; return; }
  if (CF.token()) { try { avail = await CF.api('/api/coding/languages'); } catch (e) { avail = null; } }

  app.innerHTML = '<div class="container"><div class="page-title"><h1>Coding Playground</h1><p>Write, run and submit code. Java runs locally with time and memory limits. Languages that are not set up on the server say so instead of faking output.</p></div>' +
    '<div class="layout" style="grid-template-columns:280px 1fr"><aside class="glass sidebar" id="plist"></aside><section>' +
    '<div class="glass" id="pdesc" style="margin-bottom:16px"></div>' +
    '<div class="glass"><div style="display:flex;gap:10px;flex-wrap:wrap;align-items:center"><select id="lang" style="max-width:200px">' + Object.keys(LABEL).map(function (k) { return '<option value="' + k + '">' + LABEL[k] + (avail && !avail[k] ? ' (not configured)' : '') + '</option>'; }).join('') + '</select>' +
    '<button class="btn btn-red" id="run">▶ Run</button><button class="btn btn-ghost" id="reset">Reset</button><button class="btn btn-ghost" id="submit">Submit solution</button><button class="btn btn-ghost" id="aiExplain">✨ Explain code</button><button class="btn btn-ghost" id="aiHint">✨ Hint</button></div>' +
    '<textarea id="code" class="editor" spellcheck="false" style="margin-top:12px"></textarea>' +
    '<div class="split" style="margin-top:12px"><div><label>Input (stdin)</label><textarea id="stdin" rows="5" style="font-family:Consolas,monospace"></textarea></div><div><label>Output <span id="stat" class="status"></span></label><div class="output" id="out">Run your code to see the output.</div></div></div>' +
    '<div id="subRes" style="margin-top:14px"></div></div></section></div></div>';
  var $ = function (id) { return document.getElementById(id); };

  function renderList() {
    $('plist').innerHTML = '<div class="topic-item' + (!current ? ' active' : '') + '" data-id="0">🧪 Free playground</div>' + problems.map(function (p) {
      return '<div class="topic-item' + (current && current.id === p.id ? ' active' : '') + '" data-id="' + p.id + '"><span class="badge ' + p.difficulty + '">' + p.difficulty[0] + '</span><span>' + CF.esc(p.title) + '</span></div>'; }).join('');
  }
  function select(id) {
    current = problems.find(function (p) { return p.id === id; }) || null;
    $('lang').value = 'java';
    $('code').value = current && current.starterCode ? current.starterCode : TEMPLATES.java;
    $('stdin').value = current ? current.sampleInput || '' : '';
    $('pdesc').innerHTML = current ? '<div class="kv" style="border:0"><h3>' + CF.esc(current.title) + '</h3><span class="badge ' + current.difficulty + '">' + current.difficulty + '</span></div><p>' + CF.esc(current.description) + '</p><div class="split"><div><label>Sample input</label><pre>' + CF.esc(current.sampleInput) + '</pre></div><div><label>Sample output</label><pre>' + CF.esc(current.sampleOutput) + '</pre></div></div>' : '<h3>Free playground</h3><p class="muted">Experiment with any program. Choose a problem on the left to practise with test cases.</p>';
    $('out').textContent = 'Run your code to see the output.'; $('stat').textContent = ''; $('subRes').innerHTML = ''; renderList();
  }
  $('plist').addEventListener('click', function (e) { var i = e.target.closest('.topic-item'); if (i) select(+i.dataset.id); });
  $('lang').onchange = function () { if (!current || this.value !== 'java') $('code').value = TEMPLATES[this.value]; else $('code').value = current.starterCode || TEMPLATES.java; };
  $('reset').onclick = function () { if (confirm('Reset the editor to the starting code?')) { var l = $('lang').value; $('code').value = (current && l === 'java' && current.starterCode) ? current.starterCode : TEMPLATES[l]; } };
  $('code').addEventListener('keydown', function (e) {
    if (e.key === 'Tab') { e.preventDefault(); var s = this.selectionStart; this.value = this.value.slice(0, s) + '    ' + this.value.slice(this.selectionEnd); this.selectionStart = this.selectionEnd = s + 4; }
  });

  $('run').onclick = async function () {
    if (!CF.requireLogin()) return;
    var btn = this; btn.disabled = true; $('stat').textContent = 'Running...'; $('stat').className = 'status'; $('out').textContent = '';
    try {
      var r = await CF.api('/api/coding/run', { method: 'POST', body: { language: $('lang').value, code: $('code').value, input: $('stdin').value } });
      $('stat').textContent = r.status + (r.configured ? ' (' + r.timeMs + ' ms)' : ''); $('stat').className = 'status ' + r.status;
      $('out').textContent = (r.stdout || '') + (r.stderr ? (r.stdout ? '\n' : '') + r.stderr : '') || '(no output)';
    } catch (e) { $('stat').textContent = 'ERROR'; $('stat').className = 'status ERROR'; $('out').textContent = e.message; }
    btn.disabled = false;
  };
  $('submit').onclick = async function () {
    if (!CF.requireLogin()) return;
    if (!current) { CF.toast('Select a problem on the left to submit a solution.', ''); return; }
    var btn = this; btn.disabled = true; $('subRes').innerHTML = '<p class="muted">Judging against test cases...</p>';
    try {
      var r = await CF.api('/api/coding/submit', { method: 'POST', body: { problemId: current.id, language: $('lang').value, code: $('code').value } });
      $('subRes').innerHTML = '<div class="alert ' + (r.status === 'ACCEPTED' ? 'ok' : 'err') + '"><span class="status ' + r.status + '">' + r.status.replace('_', ' ') + '</span> - passed ' + r.passed + ' of ' + r.total + ' test cases</div>' +
        r.details.map(function (d) { return '<div class="kv"><span>Test case ' + d.case + '</span><span class="status ' + d.status + '">' + d.status + '</span></div>' + (d.expected !== undefined ? '<pre>Expected: ' + CF.esc(d.expected) + '\nYour output: ' + CF.esc(d.actual) + '</pre>' : '') + (d.error ? '<pre>' + CF.esc(d.error) + '</pre>' : ''); }).join('');
      CF.rewards(r); if (r.status === 'ACCEPTED') CF.celebrate();
    } catch (e) { $('subRes').innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
    btn.disabled = false;
  };
  $('aiExplain').onclick = function () { CF.askAI('Explain this code line by line.', 'explain-code', $('code').value); };
  $('aiHint').onclick = function () { CF.askAI(current ? 'Give me a hint for: ' + current.title + '. ' + current.description : 'Give me a hint to improve my code.', 'hint', $('code').value); };

  select(+CF.param('problem') || 0);
})();
