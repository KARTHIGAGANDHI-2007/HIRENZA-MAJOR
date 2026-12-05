/* Login and registration pages. */
(function () {
  'use strict';
  var EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  function safeNext() {
    var n = CF.param('next');
    return n && /^[A-Za-z0-9_.\-]+(\?[A-Za-z0-9_=&.\-%]*)?$/.test(n) ? n : null;
  }
  function go(user) { location.href = safeNext() || (user.role === 'ADMIN' ? 'admin.html' : 'dashboard.html'); }
  function setErr(id, msg) { var e = document.getElementById(id); if (e) e.textContent = msg || ''; }

  var login = document.getElementById('loginForm');
  if (login) {
    if (CF.token() && CF.user()) go(CF.user());
    login.addEventListener('submit', async function (ev) {
      ev.preventDefault();
      var email = login.email.value.trim(), pw = login.password.value, box = document.getElementById('formAlert');
      setErr('emailErr', ''); setErr('pwErr', ''); box.innerHTML = '';
      var bad = false;
      if (!EMAIL_RE.test(email)) { setErr('emailErr', 'Enter a valid email address'); bad = true; }
      if (!pw) { setErr('pwErr', 'Password is required'); bad = true; }
      if (bad) return;
      var btn = login.querySelector('button[type=submit]'); btn.disabled = true;
      try {
        var r = await CF.api('/api/auth/login', { method: 'POST', body: { email: email, password: pw } });
        CF.setAuth(r.token, r.user); go(r.user);
      } catch (e) { box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; btn.disabled = false; }
    });
  }

  var reg = document.getElementById('registerForm');
  if (reg) {
    if (CF.token() && CF.user()) go(CF.user());
    reg.addEventListener('submit', async function (ev) {
      ev.preventDefault();
      var name = reg.name.value.trim(), email = reg.email.value.trim(), pw = reg.password.value, pw2 = reg.confirm.value, box = document.getElementById('formAlert');
      ['nameErr', 'emailErr', 'pwErr', 'pw2Err'].forEach(function (i) { setErr(i, ''); }); box.innerHTML = '';
      var bad = false;
      if (!name) { setErr('nameErr', 'Name is required'); bad = true; }
      if (!EMAIL_RE.test(email)) { setErr('emailErr', 'Enter a valid email address'); bad = true; }
      if (pw.length < 8 || !/[A-Za-z]/.test(pw) || !/\d/.test(pw)) { setErr('pwErr', 'At least 8 characters with a letter and a number'); bad = true; }
      if (pw !== pw2) { setErr('pw2Err', 'Passwords do not match'); bad = true; }
      if (bad) return;
      var btn = reg.querySelector('button[type=submit]'); btn.disabled = true;
      try {
        var r = await CF.api('/api/auth/register', { method: 'POST', body: { name: name, email: email, password: pw } });
        CF.setAuth(r.token, r.user); go(r.user);
      } catch (e) {
        var f = e.data && e.data.fields;
        if (f) { setErr('nameErr', f.name); setErr('emailErr', f.email); setErr('pwErr', f.password); }
        box.innerHTML = '<div class="alert err">' + CF.esc(e.message) + '</div>'; btn.disabled = false;
      }
    });
  }
})();
