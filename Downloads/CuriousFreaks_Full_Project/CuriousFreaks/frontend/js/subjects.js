/* Explore Subjects page: all subjects grouped by category. */
(async function () {
  'use strict';
  var box = document.getElementById('subjectGroups');
  try {
    var list = await CF.api('/api/subjects'), groups = {};
    list.forEach(function (s) { (groups[s.category || 'Other'] = groups[s.category || 'Other'] || []).push(s); });
    box.innerHTML = Object.keys(groups).map(function (g) {
      return '<h2 style="margin:22px 0 4px">' + CF.esc(g) + '</h2><div class="grid" style="margin-top:12px">' + groups[g].map(function (s) {
        return CF.card({ href: 'subject.html?slug=' + s.slug, icon: s.icon, title: s.name, text: s.description, badges: [s.topicCount + ' topics'], hueKey: s.name }); }).join('') + '</div>';
    }).join('');
  } catch (e) { box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; }
})();
