/* My Space: notes library, study planner, bookmarks, performance reports. */
(function () {
  'use strict';
  if (!CF.requireLogin()) return;
  var app = document.getElementById('app'), TABS = [['notes', '📝 Notes Library'], ['planner', '🗓️ Study Planner'], ['bookmarks', '⭐ Bookmarks'], ['reports', '📄 Reports']], active = (location.hash || '#notes').slice(1);
  if (!TABS.some(function (t) { return t[0] === active; })) active = 'notes';
  app.innerHTML = '<div class="container"><div class="page-title"><h1>My Space</h1><p>Your notes, study schedule, bookmarks and reports.</p></div><div class="tabs" id="mtabs">' + TABS.map(function (t) { return '<button class="tab" data-t="' + t[0] + '">' + t[1] + '</button>'; }).join('') + '</div><div id="pane"></div></div>';
  var pane = document.getElementById('pane');
  function fail(e) { pane.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  function modal(title, bodyHtml, onSave) {
    var bg = document.createElement('div'); bg.className = 'modal-bg'; bg.innerHTML = '<div class="modal"><h3>' + title + '</h3>' + bodyHtml + '<div class="actions-row"><button class="btn btn-red" id="mSave">Save</button><button class="btn btn-ghost" id="mCancel">Cancel</button></div></div>';
    document.body.appendChild(bg);
    bg.querySelector('#mCancel').onclick = function () { bg.remove(); };
    bg.querySelector('#mSave').onclick = async function () { try { await onSave(bg); bg.remove(); } catch (e) { CF.toast(e.message, 'err'); } };
  }

  async function notes() {
    var all = await CF.api('/api/notes');
    pane.innerHTML = '<div class="actions-row"><input id="nSearch" placeholder="Search notes..." style="max-width:320px"><button class="btn btn-red" id="nNew">+ New note</button></div><div class="grid" id="nGrid"></div>';
    function draw() {
      var q = document.getElementById('nSearch').value.toLowerCase();
      var f = all.filter(function (n) { return (n.title + ' ' + (n.content || '')).toLowerCase().indexOf(q) >= 0; });
      document.getElementById('nGrid').innerHTML = f.map(function (n) { return '<div class="glass"><h3>' + CF.esc(n.title) + '</h3><p class="hint">' + CF.fmtDate(n.updatedAt) + (n.topicTitle ? ' - ' + CF.esc(n.topicTitle) : '') + '</p><p style="white-space:pre-wrap;margin:8px 0;max-height:140px;overflow:auto">' + CF.esc(n.content || '') + '</p><div class="actions-row"><button class="btn btn-ghost btn-sm" data-e="' + n.id + '">Edit</button><button class="btn btn-ghost btn-sm" data-d="' + n.id + '">Delete</button></div></div>'; }).join('') || '<div class="empty">No notes found.</div>';
      pane.querySelectorAll('[data-e]').forEach(function (b) { b.onclick = function () { edit(all.find(function (n) { return n.id === +b.dataset.e; })); }; });
      pane.querySelectorAll('[data-d]').forEach(function (b) { b.onclick = async function () { if (!confirm('Delete this note?')) return; try { await CF.api('/api/notes/' + b.dataset.d, { method: 'DELETE' }); all = all.filter(function (n) { return n.id !== +b.dataset.d; }); draw(); } catch (e) { CF.toast(e.message, 'err'); } }; });
    }
    function edit(n) {
      modal(n ? 'Edit note' : 'New note', '<label>Title</label><input id="mT" maxlength="200" value="' + CF.esc(n ? n.title : '') + '"><label>Content</label><textarea id="mC" rows="8">' + CF.esc(n ? n.content : '') + '</textarea>', async function (bg) {
        var t = bg.querySelector('#mT').value.trim(); if (!t) throw new Error('Title is required');
        var body = { topicId: n ? n.topicId : null, title: t, content: bg.querySelector('#mC').value };
        var r = n ? await CF.api('/api/notes/' + n.id, { method: 'PUT', body: body }) : await CF.api('/api/notes', { method: 'POST', body: body });
        if (n) all = all.map(function (x) { return x.id === n.id ? r : x; }); else { all.unshift(r); CF.rewards(r); }
        draw();
      });
    }
    document.getElementById('nSearch').oninput = draw; document.getElementById('nNew').onclick = function () { edit(null); }; draw();
  }

  async function planner() {
    var items = await CF.api('/api/planner'), today = new Date().toISOString().slice(0, 10);
    var byDate = {}; items.forEach(function (i) { (byDate[i.planDate] = byDate[i.planDate] || []).push(i); });
    pane.innerHTML = '<div class="split"><div class="glass"><h3>Add a task</h3><label>Date</label><input type="date" id="pDate" value="' + today + '"><label>Task</label><input id="pTask" maxlength="300" placeholder="e.g. Revise Joins and solve 5 SQL queries"><div class="actions-row"><button class="btn btn-red" id="pAdd">Add task</button><button class="btn btn-ghost" id="pAuto">Auto-plan 7 days from my weak topics</button></div></div><div class="glass"><h3>Schedule</h3>' +
      (Object.keys(byDate).sort().map(function (d) { return '<h4 style="margin-top:12px">' + d + (d === today ? ' (today)' : '') + '</h4>' + byDate[d].map(function (i) { return '<div class="kv"><label style="margin:0;display:flex;gap:10px;align-items:center;cursor:pointer;color:#fff"><input type="checkbox" style="width:auto" data-t="' + i.id + '"' + (i.done ? ' checked' : '') + '><span style="' + (i.done ? 'text-decoration:line-through;opacity:.6' : '') + '">' + CF.esc(i.task) + '</span></label><button class="btn btn-ghost btn-sm" data-x="' + i.id + '">✕</button></div>'; }).join(''); }).join('') || '<p class="muted">No tasks yet.</p>') + '</div></div>';
    document.getElementById('pAdd').onclick = async function () {
      var task = document.getElementById('pTask').value.trim(), date = document.getElementById('pDate').value; if (!task || !date) { CF.toast('Enter a date and a task', 'err'); return; }
      try { await CF.api('/api/planner', { method: 'POST', body: { planDate: date, task: task } }); planner(); } catch (e) { CF.toast(e.message, 'err'); }
    };
    document.getElementById('pAuto').onclick = async function () { try { await CF.api('/api/planner/auto', { method: 'POST' }); planner(); } catch (e) { CF.toast(e.message, 'err'); } };
    pane.querySelectorAll('[data-t]').forEach(function (c) { c.onchange = async function () { try { await CF.api('/api/planner/' + c.dataset.t + '/toggle', { method: 'PUT' }); planner(); } catch (e) { CF.toast(e.message, 'err'); } }; });
    pane.querySelectorAll('[data-x]').forEach(function (b) { b.onclick = async function () { try { await CF.api('/api/planner/' + b.dataset.x, { method: 'DELETE' }); planner(); } catch (e) { CF.toast(e.message, 'err'); } }; });
  }

  async function bookmarks() {
    var bm = await CF.api('/api/bookmarks');
    pane.innerHTML = '<div class="grid">' + (bm.map(function (b) { return '<div class="glass"><span class="badge">' + CF.esc(b.subjectName) + '</span><h3 style="margin:8px 0">' + CF.esc(b.title) + '</h3><div class="actions-row"><a class="btn btn-red btn-sm" href="subject.html?slug=' + b.subjectSlug + '&topic=' + b.topicId + '">Open</a><button class="btn btn-ghost btn-sm" data-r="' + b.topicId + '">Remove</button></div></div>'; }).join('') || '<div class="empty">No bookmarks yet. Use the Bookmark button inside any topic.</div>') + '</div>';
    pane.querySelectorAll('[data-r]').forEach(function (b) { b.onclick = async function () { try { await CF.api('/api/bookmarks/' + b.dataset.r, { method: 'POST' }); bookmarks(); } catch (e) { CF.toast(e.message, 'err'); } }; });
  }

  async function reports() {
    var h = await CF.api('/api/quiz/attempts');
    pane.innerHTML = '<div class="glass"><h3>Performance report</h3><p class="muted">A PDF with your summary, subject averages, weak topics and recent quiz attempts.</p><div class="actions-row"><button class="btn btn-red" id="pdf">⬇ Download PDF report</button></div></div><div class="glass" style="margin-top:18px"><h3>Quiz history</h3><div class="table-wrap">' + (h.length ? '<table><tr><th>Test</th><th>Score</th><th>Time</th><th>Date</th></tr>' + h.map(function (a) { return '<tr><td>' + CF.esc(a.title) + '</td><td>' + a.correct + '/' + a.total + ' (' + Math.round(a.percentage) + '%)</td><td>' + CF.fmtTime(a.timeTaken) + '</td><td>' + CF.fmtDate(a.createdAt) + '</td></tr>'; }).join('') + '</table>' : '<p class="muted">No attempts yet.</p>') + '</div></div>';
    document.getElementById('pdf').onclick = async function () { try { var blob = await CF.api('/api/reports/performance', { blob: true }), a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'HIRENZA_Report.pdf'; a.click(); URL.revokeObjectURL(a.href); } catch (e) { CF.toast(e.message, 'err'); } };
  }

  var views = { notes: notes, planner: planner, bookmarks: bookmarks, reports: reports };
  function show(t) { active = t; history.replaceState(null, '', '#' + t); document.querySelectorAll('#mtabs .tab').forEach(function (b) { b.classList.toggle('active', b.dataset.t === t); }); pane.innerHTML = '<p class="muted">Loading...</p>'; views[t]().catch(fail); }
  document.getElementById('mtabs').addEventListener('click', function (e) { var b = e.target.closest('.tab'); if (b) show(b.dataset.t); });
  show(active);
})();
