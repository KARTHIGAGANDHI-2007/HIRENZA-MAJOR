/* Landing page: Netflix-style rows. Each row loads independently so one failure does not break the page. */
(async function () {
  'use strict';
  var u = CF.user();
  var startBtn = document.getElementById('startBtn');
  if (startBtn) startBtn.href = u ? 'dashboard.html' : 'register.html';

  async function safe(id, title, loader, more, moreLabel) {
    var el = document.getElementById(id);
    try { CF.row(el, title, await loader(), more, moreLabel); }
    catch (e) { el.innerHTML = '<div class="row-head"><h2>' + title + '</h2></div><div class="alert err">' + CF.esc(e.message) + '</div>'; }
  }
  function topicsOf(slug, limit) {
    return async function () { var d = await CF.api('/api/subjects/' + slug + '/topics'); return d.topics.slice(0, limit || 12).map(CF.topicCard); };
  }
  function subjectCards(list) {
    return list.map(function (s) { return CF.card({ href: 'subject.html?slug=' + s.slug, icon: s.icon, title: s.name, text: s.topicCount + ' topics', badges: [s.category], hueKey: s.name }); });
  }
  var dash = null;
  if (u) { try { dash = await CF.api('/api/dashboard'); } catch (e) { dash = null; } }

  safe('rowContinue', 'Continue Learning', async function () {
    if (dash && dash.continueTopics.length) return dash.continueTopics.map(CF.topicCard);
    return subjectCards(await CF.api('/api/subjects'));
  }, 'subjects.html');
  safe('rowCoding', 'Trending Coding Challenges', async function () {
    var ps = await CF.api('/api/coding/problems');
    return ps.map(function (p) { return CF.card({ href: 'coding.html?problem=' + p.id, icon: '💻', title: p.title, text: p.description.slice(0, 70) + '...', badges: [p.difficulty] }); });
  }, 'coding.html', 'Open playground');
  safe('rowJava', 'Java Learning', topicsOf('java', 21), 'subject.html?slug=java');
  safe('rowAptitude', 'Aptitude Preparation', topicsOf('aptitude', 16), 'aptitude.html');
  safe('rowSql', 'SQL Mastery', topicsOf('sql-dbms', 16), 'sql.html');
  safe('rowDsa', 'DSA Practice', topicsOf('dsa', 12), 'dsa.html');
  safe('rowInterview', 'Interview Preparation', async function () {
    return [['Technical', '💼', 'OOP, DBMS, OS and networks'], ['HR', '🤝', 'Tell me about yourself and more'], ['Java', '☕', 'Core Java questions'], ['SQL', '🗄️', 'Queries and theory'], ['Aptitude', '🔢', 'Solved aptitude samples'], ['Common', '🎤', 'Placement favourites']]
      .map(function (c) { return CF.card({ href: 'interview.html?cat=' + c[0], icon: c[1], title: c[0] + ' Interview', text: c[2], badges: ['Practice'] }); });
  }, 'interview.html');
  safe('rowPlacement', 'Placement Preparation', async function () {
    return ['TCS', 'Infosys', 'Wipro', 'Accenture', 'Cognizant', 'Capgemini', 'HCL'].map(function (c) {
      return CF.card({ href: 'placement.html#' + c.toLowerCase(), icon: '🏢', title: c + ' Preparation', text: 'General preparation guide (unofficial)', badges: ['Guide'] });
    });
  }, 'placement.html');
  safe('rowDaily', 'Daily Challenges', async function () {
    var ch = await CF.api('/api/challenges');
    return ch.map(function (c) {
      return CF.card({ href: u ? 'dashboard.html#challenges' : 'login.html', icon: c.type === 'APTITUDE' ? '🧮' : c.type === 'WEEKLY' ? '🏆' : '⚡', title: (c.type === 'WEEKLY' ? 'Weekly: ' : 'Daily: ') + c.title, text: '+' + c.xpReward + ' XP' + (c.completed ? ' - completed' : ''), badges: [c.type === 'WEEKLY' ? 'Hard' : 'Easy'] });
    });
  }, u ? 'dashboard.html#challenges' : 'login.html', u ? 'Open' : 'Log in');
  safe('rowRecommended', 'Recommended for You', async function () {
    if (dash && dash.recommendedTopics.length) return dash.recommendedTopics.map(CF.topicCard);
    return subjectCards((await CF.api('/api/subjects')).filter(function (s) { return s.category !== 'Placement'; }));
  }, 'subjects.html');
  safe('rowAchievements', 'Student Achievements', async function () {
    var lb = await CF.api('/api/leaderboard');
    var cards = lb.slice(0, 8).map(function (r) {
      return CF.card({ href: 'dashboard.html#leaderboard', icon: r.rank === 1 ? '🥇' : r.rank === 2 ? '🥈' : r.rank === 3 ? '🥉' : '🎖️', title: '#' + r.rank + ' ' + r.name, text: r.xp + ' XP - level ' + r.level, badges: [r.streak + ' day streak'] });
    });
    return cards;
  }, 'dashboard.html#leaderboard', 'Leaderboard');
})();
