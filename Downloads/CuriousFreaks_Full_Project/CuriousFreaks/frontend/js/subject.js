/* Subject learning page: topic list, lesson, completion, bookmarks, notes, navigation. */
(async function () {
  'use strict';
  var slug = document.body.dataset.slug || CF.param('slug');
  var root = document.getElementById('app');
  if (!slug) { location.href = 'subjects.html'; return; }
  var data;
  try { data = await CF.api('/api/subjects/' + encodeURIComponent(slug) + '/topics'); }
  catch (e) { root.innerHTML = '<div class="container"><div class="alert err">' + CF.esc(e.message) + '</div><a class="btn btn-ghost" href="subjects.html">Back to subjects</a></div>'; return; }
  var subject = data.subject, topics = data.topics, level = 'All', currentId = null, logged = !!CF.token();
  document.title = subject.name + ' | HIRENZA';

  root.innerHTML = '<div class="container"><div class="page-title"><h1>' + subject.icon + ' ' + CF.esc(subject.name) + '</h1><p>' + CF.esc(subject.description) + '</p></div>' +
    '<div class="glass" style="margin-bottom:18px"><div class="kv" style="border:0"><span id="progText"></span><a class="btn btn-ghost btn-sm" href="quiz.html?subject=' + subject.id + '">Take a quiz on this subject</a></div><div class="progress"><i id="progBar" style="width:0"></i></div></div>' +
    '<div class="tabs" id="levelTabs">' + ['All', 'Beginner', 'Intermediate', 'Advanced'].map(function (l) { return '<button class="tab' + (l === 'All' ? ' active' : '') + '" data-l="' + l + '">' + l + '</button>'; }).join('') + '</div>' +
    '<div class="layout"><aside class="glass sidebar" id="topicList"></aside><section class="glass lesson" id="lesson"><p class="muted">Select a topic to start learning.</p></section></div></div>';

  function renderList() {
    var done = topics.filter(function (t) { return t.completed; }).length;
    document.getElementById('progText').textContent = (logged ? done + ' of ' + topics.length + ' topics completed' : topics.length + ' topics - log in to track progress');
    document.getElementById('progBar').style.width = (topics.length ? done * 100 / topics.length : 0) + '%';
    document.getElementById('topicList').innerHTML = topics.filter(function (t) { return level === 'All' || t.level === level; }).map(function (t) {
      return '<div class="topic-item' + (t.id === currentId ? ' active' : '') + '" data-id="' + t.id + '"><span class="tick' + (t.completed ? ' on' : '') + '">' + (t.completed ? '✓' : '') + '</span><span>' + CF.esc(t.title) + '</span></div>';
    }).join('') || '<p class="muted">No topics at this level.</p>';
  }
  document.getElementById('levelTabs').addEventListener('click', function (e) {
    var b = e.target.closest('.tab'); if (!b) return;
    level = b.dataset.l; document.querySelectorAll('#levelTabs .tab').forEach(function (x) { x.classList.toggle('active', x === b); }); renderList();
  });
  document.getElementById('topicList').addEventListener('click', function (e) {
    var i = e.target.closest('.topic-item'); if (i) loadTopic(+i.dataset.id);
  });

  async function loadTopic(id) {
    var box = document.getElementById('lesson'); box.innerHTML = '<p class="muted">Loading...</p>';
    try {
      var d = await CF.api('/api/topics/' + id), t = d.topic; currentId = id;
      history.replaceState(null, '', '?slug=' + encodeURIComponent(slug) + '&topic=' + id);
      var practice = t.practiceQuestions ? '<h3 style="margin-top:20px">Practice questions</h3><ul style="margin:8px 0 0 20px">' + t.practiceQuestions.split('\n').map(function (q) { return '<li>' + CF.esc(q) + '</li>'; }).join('') + '</ul>' : '';
      box.innerHTML = '<span class="badge ' + t.level + '">' + t.level + '</span> <span class="hint">Topic ' + d.position + ' of ' + d.total + '</span><h1>' + CF.esc(t.title) + '</h1>' + CF.fmt(t.content || '') +
        (t.codeExample ? '<h3 style="margin-top:18px">Example</h3><pre><code>' + CF.esc(t.codeExample) + '</code></pre>' : '') + practice +
        '<div class="actions-row"><button class="btn btn-red" id="doneBtn">' + (d.completed ? '✓ Completed (click to undo)' : 'Mark as completed') + '</button><button class="btn btn-ghost" id="bmBtn">' + (d.bookmarked ? '★ Bookmarked' : '☆ Bookmark') + '</button>' +
        '<button class="btn btn-ghost" id="aiBtn">✨ Explain with AI</button></div>' +
        '<div class="actions-row"><button class="btn btn-ghost" id="prevBtn"' + (d.prevId ? '' : ' disabled') + '>&larr; Previous</button><button class="btn btn-ghost" id="nextBtn"' + (d.nextId ? '' : ' disabled') + '>Next &rarr;</button></div>' +
        '<h3 style="margin-top:18px">My notes</h3><textarea id="noteText" rows="4" placeholder="' + (logged ? 'Write your personal notes for this topic...' : 'Log in to save notes') + '"></textarea><div class="actions-row"><button class="btn btn-ghost btn-sm" id="noteSave">Save note</button></div>';
      var done = d.completed, noteId = null;
      document.getElementById('prevBtn').onclick = function () { loadTopic(d.prevId); };
      document.getElementById('nextBtn').onclick = function () { loadTopic(d.nextId); };
      document.getElementById('aiBtn').onclick = function () { CF.askAI('Explain "' + t.title + '" in ' + subject.name + ' from zero, with a simple example.', 'tutor'); };
      document.getElementById('doneBtn').onclick = async function () {
        if (!CF.requireLogin()) return;
        try {
          var r;
          if (done) { await CF.api('/api/topics/' + id + '/complete', { method: 'DELETE' }); done = false; }
          else { r = await CF.api('/api/topics/' + id + '/complete', { method: 'POST' }); done = true; CF.rewards(r); if (!r.newBadges.length && r.newlyCompleted) CF.toast('Topic completed!', 'ok'); }
          topics.forEach(function (x) { if (x.id === id) x.completed = done; });
          this.textContent = done ? '✓ Completed (click to undo)' : 'Mark as completed'; renderList();
        } catch (e) { CF.toast(e.message, 'err'); }
      };
      document.getElementById('bmBtn').onclick = async function () {
        if (!CF.requireLogin()) return;
        try { var r = await CF.api('/api/bookmarks/' + id, { method: 'POST' }); this.textContent = r.bookmarked ? '★ Bookmarked' : '☆ Bookmark'; } catch (e) { CF.toast(e.message, 'err'); }
      };
      if (logged) {
        try {
          var notes = await CF.api('/api/notes?topicId=' + id);
          if (notes.length) { noteId = notes[0].id; document.getElementById('noteText').value = notes[0].content || ''; }
        } catch (e) { /* notes are optional */ }
      }
      document.getElementById('noteSave').onclick = async function () {
        if (!CF.requireLogin()) return;
        var content = document.getElementById('noteText').value;
        try {
          var body = { topicId: id, title: 'Notes: ' + t.title, content: content };
          var r = noteId ? await CF.api('/api/notes/' + noteId, { method: 'PUT', body: body }) : await CF.api('/api/notes', { method: 'POST', body: body });
          noteId = r.id; CF.toast('Note saved', 'ok'); CF.rewards(r);
        } catch (e) { CF.toast(e.message, 'err'); }
      };
      renderList();
      box.scrollIntoView({ behavior: 'smooth', block: 'start' });
    } catch (e) { box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }

  renderList();
  var want = +CF.param('topic');
  if (want && topics.some(function (t) { return t.id === want; })) loadTopic(want);
  else if (topics.length) { var first = topics.find(function (t) { return !t.completed; }) || topics[0]; loadTopic(first.id); }
})();
