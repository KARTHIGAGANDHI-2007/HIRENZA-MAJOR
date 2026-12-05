/* Admin dashboard with its own login. The backend enforces the ADMIN role on every /api/admin endpoint. */
(function () {
  'use strict';
  var app = document.getElementById('app'), subjects = [];
  var u = CF.user();
  if (!CF.token() || !u || u.role !== 'ADMIN') loginView(); else dash();

  function loginView() {
    app.innerHTML = '<div class="auth-wrap"><div class="glass auth-card"><h1>Admin login</h1><p class="muted">Restricted area for administrators.</p><div id="aAlert"></div><form id="aForm" novalidate><label>Email</label><input name="email" type="email" autocomplete="username"><label>Password</label><input name="password" type="password" autocomplete="current-password"><div class="actions-row"><button class="btn btn-red" type="submit" style="width:100%">Sign in</button></div></form></div></div>';
    document.getElementById('aForm').onsubmit = async function (e) {
      e.preventDefault(); var f = e.target;
      try {
        var r = await CF.api('/api/auth/login', { method: 'POST', body: { email: f.email.value.trim(), password: f.password.value } });
        if (r.user.role !== 'ADMIN') { document.getElementById('aAlert').innerHTML = '<div class="alert err">This account is not an administrator.</div>'; return; }
        CF.setAuth(r.token, r.user); location.reload();
      } catch (er) { document.getElementById('aAlert').innerHTML = '<div class="alert err">' + CF.esc(er.message) + '</div>'; }
    };
  }

  function modal(title, fields, init, onSave) {
    init = init || {};
    var bg = document.createElement('div'); bg.className = 'modal-bg';
    bg.innerHTML = '<div class="modal"><h3>' + title + '</h3><div id="mErr"></div>' + fields.map(function (f) {
      var v = init[f.name] == null ? (f.def == null ? '' : f.def) : init[f.name], inp;
      if (f.type === 'textarea') inp = '<textarea name="' + f.name + '" rows="' + (f.rows || 4) + '">' + CF.esc(v) + '</textarea>';
      else if (f.type === 'select') inp = '<select name="' + f.name + '">' + f.options.map(function (o) { var val = typeof o === 'object' ? o.v : o, lab = typeof o === 'object' ? o.l : o; return '<option value="' + CF.esc(val) + '"' + (String(val) === String(v) ? ' selected' : '') + '>' + CF.esc(lab) + '</option>'; }).join('') + '</select>';
      else inp = '<input name="' + f.name + '" type="' + (f.type || 'text') + '" value="' + CF.esc(v) + '">';
      return '<label>' + f.label + '</label>' + inp;
    }).join('') + '<div class="actions-row"><button class="btn btn-red" id="mSave">Save</button><button class="btn btn-ghost" id="mCancel">Cancel</button></div></div>';
    document.body.appendChild(bg);
    bg.querySelector('#mCancel').onclick = function () { bg.remove(); };
    bg.querySelector('#mSave').onclick = async function () {
      var out = {}; fields.forEach(function (f) { var el = bg.querySelector('[name="' + f.name + '"]'); out[f.name] = f.type === 'number' || f.num ? (el.value === '' ? null : +el.value) : el.value; });
      try { await onSave(out); bg.remove(); } catch (e) { bg.querySelector('#mErr').innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
    };
  }

  async function dash() {
    app.innerHTML = '<div class="container"><div class="page-title"><h1>Admin Dashboard</h1><p>Signed in as ' + CF.esc(u.name) + '</p></div><div class="tabs" id="atabs">' + [['students', 'Students'], ['subjects', 'Subjects'], ['topics', 'Topics'], ['questions', 'Quiz questions'], ['attempts', 'Quiz attempts']].map(function (t) { return '<button class="tab" data-t="' + t[0] + '">' + t[1] + '</button>'; }).join('') + '</div><div class="glass" id="apane"></div></div>';
    try { subjects = await CF.api('/api/subjects'); } catch (e) { /* handled per tab */ }
    document.getElementById('atabs').onclick = function (e) { var b = e.target.closest('.tab'); if (b) show(b.dataset.t); };
    show('students');
  }
  var pane = function () { return document.getElementById('apane'); };
  function show(t) {
    document.querySelectorAll('#atabs .tab').forEach(function (b) { b.classList.toggle('active', b.dataset.t === t); });
    pane().innerHTML = '<p class="muted">Loading...</p>';
    ({ students: students, subjects: subjectsTab, topics: topics, questions: questions, attempts: attempts })[t]().catch(function (e) { if (e.status === 401 || e.status === 403) { CF.clearAuth(); location.reload(); } else pane().innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; });
  }
  async function del(path, again) { if (!confirm('Delete this item? This cannot be undone.')) return; try { await CF.api(path, { method: 'DELETE' }); CF.toast('Deleted', 'ok'); again(); } catch (e) { CF.toast(e.message, 'err'); } }
  var subjOpts = function () { return subjects.map(function (s) { return { v: s.id, l: s.name }; }); };

  async function students() {
    var l = await CF.api('/api/admin/students');
    pane().innerHTML = '<h3>Students (' + l.length + ')</h3><div class="table-wrap"><table><tr><th>Name</th><th>Email</th><th>XP</th><th>Streak</th><th>Quizzes</th><th>Avg score</th><th></th></tr>' + l.map(function (s) { return '<tr><td>' + CF.esc(s.name) + '</td><td>' + CF.esc(s.email) + '</td><td>' + s.xp + '</td><td>' + s.streak + '</td><td>' + s.quizzes + '</td><td>' + s.averageScore + '%</td><td><button class="btn btn-ghost btn-sm" data-p="' + s.id + '">Performance</button></td></tr>'; }).join('') + '</table></div><div id="perf"></div>';
    pane().querySelectorAll('[data-p]').forEach(function (b) {
      b.onclick = async function () {
        try {
          var d = await CF.api('/api/admin/students/' + b.dataset.p + '/performance');
          document.getElementById('perf').innerHTML = '<div class="glass" style="margin-top:16px"><h3>' + CF.esc(d.name) + '</h3><div class="cols"><div class="stat"><b>' + d.quizzesAttempted + '</b><span>Quizzes</span></div><div class="stat"><b>' + d.averageScore + '%</b><span>Average</span></div><div class="stat"><b>' + d.completedTopics + '/' + d.totalTopics + '</b><span>Topics</span></div><div class="stat"><b>' + d.codingSolved + '</b><span>Problems solved</span></div></div><h4 style="margin-top:12px">Weak topics</h4>' + (d.weakTopics.map(function (t) { return '<div class="kv"><span>' + CF.esc(t.subject) + ' / ' + CF.esc(t.topic) + '</span><b>' + t.accuracy + '%</b></div>'; }).join('') || '<p class="muted">None detected.</p>') + '</div>';
        } catch (e) { CF.toast(e.message, 'err'); }
      };
    });
  }
  async function subjectsTab() {
    subjects = await CF.api('/api/subjects');
    var F = [{ name: 'slug', label: 'Slug (lowercase-with-hyphens)' }, { name: 'name', label: 'Name' }, { name: 'description', label: 'Description', type: 'textarea', rows: 2 }, { name: 'icon', label: 'Icon (emoji)' }, { name: 'category', label: 'Category' }, { name: 'displayOrder', label: 'Display order', type: 'number' }];
    pane().innerHTML = '<div class="actions-row"><button class="btn btn-red" id="add">+ Add subject</button></div><div class="table-wrap"><table><tr><th>Order</th><th>Name</th><th>Slug</th><th>Topics</th><th></th></tr>' + subjects.map(function (s, i) { return '<tr><td>' + (i + 1) + '</td><td>' + s.icon + ' ' + CF.esc(s.name) + '</td><td>' + CF.esc(s.slug) + '</td><td>' + s.topicCount + '</td><td><button class="btn btn-ghost btn-sm" data-e="' + s.id + '">Edit</button> <button class="btn btn-ghost btn-sm" data-d="' + s.id + '">Delete</button></td></tr>'; }).join('') + '</table></div>';
    document.getElementById('add').onclick = function () { modal('Add subject', F, {}, async function (v) { await CF.api('/api/admin/subjects', { method: 'POST', body: v }); subjectsTab(); }); };
    pane().querySelectorAll('[data-e]').forEach(function (b) { b.onclick = function () { var s = subjects.find(function (x) { return x.id === +b.dataset.e; }); modal('Edit subject', F, Object.assign({}, s, { displayOrder: subjects.indexOf(s) + 1 }), async function (v) { await CF.api('/api/admin/subjects/' + s.id, { method: 'PUT', body: v }); subjectsTab(); }); }; });
    pane().querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { del('/api/admin/subjects/' + b.dataset.d, subjectsTab); }; });
  }
  var topicFilter = '';
  async function topics() {
    var l = await CF.api('/api/admin/topics' + (topicFilter ? '?subjectId=' + topicFilter : ''));
    var F = [{ name: 'subjectId', label: 'Subject', type: 'select', options: subjOpts(), num: true }, { name: 'title', label: 'Title' }, { name: 'level', label: 'Level', type: 'select', options: ['Beginner', 'Intermediate', 'Advanced'] }, { name: 'content', label: 'Lesson content', type: 'textarea', rows: 6 }, { name: 'codeExample', label: 'Code example', type: 'textarea', rows: 4 }, { name: 'practiceQuestions', label: 'Practice questions (one per line)', type: 'textarea', rows: 3 }, { name: 'sortOrder', label: 'Sort order', type: 'number' }];
    pane().innerHTML = '<div class="actions-row"><select id="tf" style="max-width:260px"><option value="">All subjects</option>' + subjects.map(function (s) { return '<option value="' + s.id + '"' + (String(s.id) === topicFilter ? ' selected' : '') + '>' + CF.esc(s.name) + '</option>'; }).join('') + '</select><button class="btn btn-red" id="add">+ Add topic</button></div><div class="table-wrap"><table><tr><th>Subject</th><th>#</th><th>Title</th><th>Level</th><th></th></tr>' + l.map(function (t) { return '<tr><td>' + CF.esc(t.subject.name) + '</td><td>' + t.sortOrder + '</td><td>' + CF.esc(t.title) + '</td><td>' + t.level + '</td><td><button class="btn btn-ghost btn-sm" data-e="' + t.id + '">Edit</button> <button class="btn btn-ghost btn-sm" data-d="' + t.id + '">Delete</button></td></tr>'; }).join('') + '</table></div>';
    document.getElementById('tf').onchange = function () { topicFilter = this.value; topics().catch(function (e) { CF.toast(e.message, 'err'); }); };
    document.getElementById('add').onclick = function () { modal('Add topic', F, { subjectId: topicFilter || (subjects[0] && subjects[0].id), sortOrder: l.length + 1 }, async function (v) { await CF.api('/api/admin/topics', { method: 'POST', body: v }); topics(); }); };
    pane().querySelectorAll('[data-e]').forEach(function (b) { b.onclick = function () { var t = l.find(function (x) { return x.id === +b.dataset.e; }); modal('Edit topic', F, Object.assign({}, t, { subjectId: t.subject.id }), async function (v) { await CF.api('/api/admin/topics/' + t.id, { method: 'PUT', body: v }); topics(); }); }; });
    pane().querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { del('/api/admin/topics/' + b.dataset.d, topics); }; });
  }
  var qFilter = '';
  async function questions() {
    var l = await CF.api('/api/admin/questions' + (qFilter ? '?subjectId=' + qFilter : ''));
    var F = [{ name: 'subjectId', label: 'Subject', type: 'select', options: subjOpts(), num: true }, { name: 'topicTag', label: 'Topic tag (use the topic title for weak-topic detection)' }, { name: 'difficulty', label: 'Difficulty', type: 'select', options: ['Easy', 'Medium', 'Hard'] }, { name: 'questionText', label: 'Question', type: 'textarea', rows: 3 }, { name: 'optionA', label: 'Option A' }, { name: 'optionB', label: 'Option B' }, { name: 'optionC', label: 'Option C' }, { name: 'optionD', label: 'Option D' }, { name: 'correctOption', label: 'Correct option', type: 'select', options: [{ v: 0, l: 'A' }, { v: 1, l: 'B' }, { v: 2, l: 'C' }, { v: 3, l: 'D' }], num: true }, { name: 'explanation', label: 'Explanation', type: 'textarea', rows: 2 }];
    pane().innerHTML = '<div class="actions-row"><select id="qf" style="max-width:260px"><option value="">All subjects</option>' + subjects.map(function (s) { return '<option value="' + s.id + '"' + (String(s.id) === qFilter ? ' selected' : '') + '>' + CF.esc(s.name) + '</option>'; }).join('') + '</select><button class="btn btn-red" id="add">+ Add question</button></div><p class="hint">' + l.length + ' questions</p><div class="table-wrap"><table><tr><th>Subject</th><th>Question</th><th>Diff.</th><th></th></tr>' + l.slice(0, 200).map(function (q) { return '<tr><td>' + CF.esc(q.subject.name) + '</td><td>' + CF.esc(q.questionText.slice(0, 90)) + '</td><td>' + q.difficulty + '</td><td><button class="btn btn-ghost btn-sm" data-e="' + q.id + '">Edit</button> <button class="btn btn-ghost btn-sm" data-d="' + q.id + '">Delete</button></td></tr>'; }).join('') + '</table></div>' + (l.length > 200 ? '<p class="hint">Showing the first 200. Filter by subject to see more.</p>' : '');
    document.getElementById('qf').onchange = function () { qFilter = this.value; questions().catch(function (e) { CF.toast(e.message, 'err'); }); };
    document.getElementById('add').onclick = function () { modal('Add question', F, { subjectId: qFilter || (subjects[0] && subjects[0].id) }, async function (v) { await CF.api('/api/admin/questions', { method: 'POST', body: v }); questions(); }); };
    pane().querySelectorAll('[data-e]').forEach(function (b) { b.onclick = function () { var q = l.find(function (x) { return x.id === +b.dataset.e; }); modal('Edit question', F, Object.assign({}, q, { subjectId: q.subject.id }), async function (v) { await CF.api('/api/admin/questions/' + q.id, { method: 'PUT', body: v }); questions(); }); }; });
    pane().querySelectorAll('[data-d]').forEach(function (b) { b.onclick = function () { del('/api/admin/questions/' + b.dataset.d, questions); }; });
  }
  async function attempts() {
    var l = await CF.api('/api/admin/attempts');
    pane().innerHTML = '<h3>Latest quiz attempts</h3><div class="table-wrap">' + (l.length ? '<table><tr><th>Student</th><th>Test</th><th>Score</th><th>Time</th><th>Date</th></tr>' + l.map(function (a) { return '<tr><td>' + CF.esc(a.student) + '<div class="hint">' + CF.esc(a.email) + '</div></td><td>' + CF.esc(a.title) + '</td><td>' + a.correct + '/' + a.total + ' (' + Math.round(a.percentage) + '%)</td><td>' + CF.fmtTime(a.timeTaken) + '</td><td>' + CF.fmtDate(a.createdAt) + '</td></tr>'; }).join('') + '</table>' : '<p class="muted">No attempts yet.</p>') + '</div>';
  }
})();
