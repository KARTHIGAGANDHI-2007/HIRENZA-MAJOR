/* Placement page: roadmap, company guides (general, unofficial), resume and communication tips, tracker. */
(function () {
  'use strict';
  var COMPANIES = {
    TCS: { stages: 'Commonly reported: online test (aptitude, reasoning, verbal; coding for some roles), then technical and HR interviews.', focus: ['Quantitative aptitude and logical reasoning', 'Basic programming in one language', 'A project you can explain clearly', 'Clear communication'], subjects: ['aptitude', 'logical-reasoning', 'verbal-ability'] },
    Infosys: { stages: 'Commonly reported: online assessment (reasoning, maths, verbal, pseudocode or programming for some roles), then interviews.', focus: ['Logical reasoning and puzzles', 'Pseudocode tracing', 'Core fundamentals of one language', 'DBMS basics'], subjects: ['logical-reasoning', 'java', 'sql-dbms'] },
    Wipro: { stages: 'Commonly reported: online assessment (aptitude, written communication, coding), then interviews.', focus: ['Aptitude speed', 'Essay or email writing', 'Basic coding problems'], subjects: ['aptitude', 'verbal-ability', 'dsa'] },
    Accenture: { stages: 'Commonly reported: cognitive and technical assessment (pseudocode, common applications, networking basics), communication assessment, then interviews.', focus: ['Pseudocode and fundamentals', 'Networking and DBMS basics', 'Spoken English'], subjects: ['computer-networks', 'sql-dbms', 'verbal-ability'] },
    Cognizant: { stages: 'Commonly reported: aptitude and technical online tests followed by interviews.', focus: ['Aptitude and reasoning', 'Programming basics', 'SQL'], subjects: ['aptitude', 'sql-dbms', 'java'] },
    Capgemini: { stages: 'Commonly reported: online games or aptitude, technical and communication assessments, then interviews.', focus: ['Reasoning', 'Verbal ability', 'Programming basics'], subjects: ['logical-reasoning', 'verbal-ability', 'c-programming'] },
    HCL: { stages: 'Commonly reported: aptitude and technical tests followed by interviews.', focus: ['Aptitude', 'One programming language', 'DBMS and networking basics'], subjects: ['aptitude', 'sql-dbms', 'computer-networks'] }
  };
  var ROADMAP = [['Foundation (months 1-2)', 'Choose one language (Java or Python). Learn syntax, loops, arrays and strings. Start quantitative aptitude formulas.'], ['Core CS (months 2-3)', 'OOP, DBMS and SQL, operating systems and networks basics. Solve one coding problem daily.'], ['DSA and Aptitude (months 3-5)', 'Arrays, strings, linked lists, stacks, queues, trees and sorting. Take weekly aptitude and reasoning tests.'], ['Projects and Resume (month 5)', 'Build one solid project, put it on GitHub and write a one-page resume.'], ['Mock tests (month 6)', 'Take full-length mock tests and mock interviews. Review weak topics from the dashboard.'], ['Apply and interview', 'Track each company below, revise company-specific patterns and practise HR answers.']];
  var RESUME = ['Keep it to one page with a clean, simple layout.', 'Start with a short objective, then education, skills, projects, internships, certifications and achievements.', 'Describe each project in one or two lines: what it does, technologies used and your contribution.', 'List only skills you can answer questions on.', 'Use a professional email address and add your GitHub link.', 'Proofread carefully; spelling errors hurt your impression.'];
  var COMM = ['Practise your self-introduction aloud until it takes under two minutes.', 'Think aloud while solving problems so the interviewer can follow you.', 'Listen to the full question before answering and ask for clarification when needed.', 'Use the STAR method for behavioural questions.', 'Maintain eye contact, a calm voice and good posture, even in online interviews.', 'Read English newspapers or articles daily to improve vocabulary.'];
  var STATUSES = ['Not Started', 'Preparing', 'Applied', 'Test Cleared', 'Interview', 'Offer', 'Rejected'];
  var app = document.getElementById('app');

  var tabs = Object.keys(COMPANIES);
  app.innerHTML = '<div class="container"><div class="page-title"><h1>Placement Preparation</h1><p>Roadmap, general company guides, resume and communication tips and a tracker. Company guides are unofficial and not affiliated with any company: always confirm the current process on the official careers page or with your placement cell.</p></div>' +
    '<h2 style="margin:10px 0">Placement roadmap</h2><div class="cols">' + ROADMAP.map(function (r, i) { return '<div class="glass"><span class="badge">Step ' + (i + 1) + '</span><h3 style="margin:8px 0 4px">' + r[0] + '</h3><p class="muted">' + r[1] + '</p></div>'; }).join('') + '</div>' +
    '<h2 style="margin:30px 0 8px">Company-wise preparation</h2><div class="tabs" id="ctabs">' + tabs.map(function (t) { return '<button class="tab" data-c="' + t + '" id="tab-' + t.toLowerCase() + '">' + t + '</button>'; }).join('') + '</div><div class="glass" id="cbox"></div>' +
    '<div class="split" style="margin-top:26px"><div class="glass"><h3>Resume guidance</h3><ul style="margin:10px 0 0 20px">' + RESUME.map(function (x) { return '<li style="margin:6px 0">' + x + '</li>'; }).join('') + '</ul></div><div class="glass"><h3>Communication skills</h3><ul style="margin:10px 0 0 20px">' + COMM.map(function (x) { return '<li style="margin:6px 0">' + x + '</li>'; }).join('') + '</ul></div></div>' +
    '<div class="cols" style="margin-top:18px"><a class="glass" href="interview.html?cat=Technical"><h3>💼 Technical interview questions</h3><p class="muted">Practise with sample answers.</p></a><a class="glass" href="interview.html?cat=HR"><h3>🤝 HR interview questions</h3><p class="muted">Structured sample answers.</p></a><a class="glass" href="quiz.html?mock=1"><h3>📝 Placement-style mock test</h3><p class="muted">Timed, mixed-subject test.</p></a><a class="glass" href="subject.html?slug=company-placement"><h3>🏢 Company preparation lessons</h3><p class="muted">Guides inside the learning module.</p></a></div>' +
    '<h2 style="margin:30px 0 8px" id="trackerTitle">Placement tracker</h2><div class="glass" id="tracker"></div></div>';

  function showCompany(name) {
    var c = COMPANIES[name];
    document.querySelectorAll('#ctabs .tab').forEach(function (b) { b.classList.toggle('active', b.dataset.c === name); });
    document.getElementById('cbox').innerHTML = '<h3>' + name + ' preparation (general guide)</h3><p>' + c.stages + '</p><h4 style="margin-top:12px">Focus areas</h4><ul style="margin:8px 0 0 20px">' + c.focus.map(function (f) { return '<li>' + f + '</li>'; }).join('') + '</ul><div class="actions-row">' + c.subjects.map(function (s) { return '<a class="btn btn-ghost btn-sm" href="subject.html?slug=' + s + '">Study: ' + s.replace(/-/g, ' ') + '</a>'; }).join('') + '<a class="btn btn-red btn-sm" href="quiz.html?mock=1">Take a mock test</a></div>';
  }
  document.getElementById('ctabs').addEventListener('click', function (e) { var b = e.target.closest('.tab'); if (b) { showCompany(b.dataset.c); history.replaceState(null, '', '#' + b.dataset.c.toLowerCase()); } });
  var hash = (location.hash || '').slice(1).toLowerCase();
  showCompany(tabs.find(function (t) { return t.toLowerCase() === hash; }) || 'TCS');

  var tbox = document.getElementById('tracker');
  async function loadTracker() {
    if (!CF.token()) { tbox.innerHTML = '<p class="muted">Log in to track your company preparation.</p><a class="btn btn-red btn-sm" href="login.html?next=placement.html">Log in</a>'; return; }
    try {
      var list = await CF.api('/api/tracker');
      tbox.innerHTML = '<div class="split"><div><label>Company</label><input id="tCompany" maxlength="100" placeholder="e.g. TCS"><label>Status</label><select id="tStatus">' + STATUSES.map(function (s) { return '<option>' + s + '</option>'; }).join('') + '</select><label>Preparation progress: <span id="tpv">0</span>%</label><input type="range" id="tProg" min="0" max="100" value="0"><label>Notes</label><textarea id="tNotes" rows="2"></textarea><div class="actions-row"><button class="btn btn-red" id="tAdd">Add to tracker</button></div></div><div class="table-wrap">' +
        (list.length ? '<table><tr><th>Company</th><th>Status</th><th>Progress</th><th></th></tr>' + list.map(function (t) { return '<tr><td><b>' + CF.esc(t.company) + '</b><div class="hint">' + CF.esc(t.notes || '') + '</div></td><td><select data-s="' + t.id + '">' + STATUSES.map(function (s) { return '<option' + (s === t.status ? ' selected' : '') + '>' + s + '</option>'; }).join('') + '</select></td><td style="min-width:110px"><div class="progress"><i style="width:' + t.progress + '%"></i></div>' + t.progress + '%</td><td><button class="btn btn-ghost btn-sm" data-d="' + t.id + '">Delete</button></td></tr>'; }).join('') + '</table>' : '<p class="muted">No companies tracked yet.</p>') + '</div></div>';
      var prog = document.getElementById('tProg'); prog.oninput = function () { document.getElementById('tpv').textContent = prog.value; };
      document.getElementById('tAdd').onclick = async function () {
        var company = document.getElementById('tCompany').value.trim(); if (!company) { CF.toast('Enter a company name', 'err'); return; }
        try { await CF.api('/api/tracker', { method: 'POST', body: { company: company, status: document.getElementById('tStatus').value, progress: +prog.value, notes: document.getElementById('tNotes').value } }); loadTracker(); } catch (e) { CF.toast(e.message, 'err'); }
      };
      tbox.querySelectorAll('select[data-s]').forEach(function (s) {
        s.onchange = async function () {
          var t = list.find(function (x) { return x.id === +s.dataset.s; });
          try { await CF.api('/api/tracker/' + t.id, { method: 'PUT', body: { company: t.company, status: s.value, progress: t.progress, notes: t.notes } }); CF.toast('Status updated', 'ok'); } catch (e) { CF.toast(e.message, 'err'); }
        };
      });
      tbox.querySelectorAll('button[data-d]').forEach(function (b) { b.onclick = async function () { if (!confirm('Remove this company from your tracker?')) return; try { await CF.api('/api/tracker/' + b.dataset.d, { method: 'DELETE' }); loadTracker(); } catch (e) { CF.toast(e.message, 'err'); } }; });
    } catch (e) { tbox.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }
  loadTracker();
})();
