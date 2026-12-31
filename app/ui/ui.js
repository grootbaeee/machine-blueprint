'use strict';
const $ = id => document.getElementById(id), api = window.blueprint;
let report = '', history = [], open = null, busy = false;
const state = t => { $('state').textContent = t; $('state').hidden = !t; };
function tab(ask) { $('hello').hidden = ask || !!report; $('plan').hidden = ask || !report; $('ask').hidden = !ask; $('tab-plan').classList.toggle('on', !ask); $('tab-ask').classList.toggle('on', ask); $(ask ? 'tab-ask' : 'tab-plan').setAttribute('aria-current', 'page'); $(ask ? 'tab-plan' : 'tab-ask').removeAttribute('aria-current'); if (ask) look(); }
$('tab-plan').onclick = () => tab(false); $('tab-ask').onclick = () => tab(true);

function emptyTalk() { const p = document.createElement('p'); p.id = 'none'; p.textContent = 'Pick a question above for an answer straight from the scan, or type your own for an AI model running on this computer.'; $('talk').textContent = ''; $('talk').append(p); }
async function scan() {
  if (busy) return; busy = true;
  for (const b of ['scan', 'scan2', 'up', 'ram', 'speed', 'pdf']) $(b).disabled = true; state('Reading this computer ...');
  const r = await api.scan($('up').checked);
  busy = false; for (const b of ['scan', 'scan2', 'up', 'speed']) $(b).disabled = false;
  $('ram').disabled = $('pdf').disabled = !report;
  if (r.error) { state('The scan failed: ' + r.error); return; }
  history = []; emptyTalk(); $('ram').disabled = false; take(r.ok); tab(!$('ask').hidden); $('pdf').disabled = false; $('scan').textContent = 'Scan again'; state('Scanned just now');
}
function take(x) { report = x.report; $('page').src = x.url; quick(); }
$('up').checked = localStorage.getItem('upgrade') !== 'off';
$('up').onchange = () => { localStorage.setItem('upgrade', $('up').checked ? 'on' : 'off'); if (report) scan(); };
async function test(b, wait, f) { if (busy) return; if (!report) { state('Scan the computer first.'); return; } busy = true; $(b).disabled = $('send').disabled = $('scan').disabled = $('up').disabled = true; state(wait); const r = await f(); busy = false; $(b).disabled = $('send').disabled = $('scan').disabled = $('up').disabled = false; if (r.error) state('No result: ' + r.error); else { take(r.ok); state(r.ok.text); } }
$('ram').onclick = () => test('ram', 'Testing the RAM for 2 seconds ...', api.ram);
const chosen = () => $('model').value ? JSON.parse($('model').value) : null;   // [address, model, needs a key]
const portOf = url => { try { const u = new URL(url); return u.port || (u.protocol === 'https:' ? '443' : '80'); } catch { return ''; } };
function needKey(url) { $('ownform').hidden = false; $('url').value = url; $('key').focus(); state('Port ' + portOf(url) + ' needs its key. Type it below and press "Use it".'); }
$('speed').onclick = () => { const c = chosen(); if (!c) { say('bad', noModel); $('tab-ask').click(); state(noPort); return; } if (c[2]) { $('tab-ask').click(); needKey(c[0]); return; } test('speed', 'Testing the model, up to 2 minutes ...', () => api.speed({ url: c[0], model: c[1] })); };
$('scan').onclick = $('scan2').onclick = scan;
api.version().then(v => { $('ver').textContent = 'Version ' + v + ', always offline'; });
$('pdf').onclick = async () => { $('pdf').disabled = true; state('Making the PDF ...'); const r = await api.pdf(); $('pdf').disabled = false; state(r.error ? 'No PDF: ' + r.error : r.ok ? 'Saved ' + r.ok : ''); };

// ---- answers straight from the scan, without any AI ----
const topics = [['What can I upgrade?', 'What you can upgrade'], ['Which models fit?', 'Which AI models it can run (estimates)'], ['What is free?', 'Slots and ports: used and free'], ['Health', 'Health'], ['Screen and battery', 'Screen, battery and other parts'], ['Security and graphics', 'System and graphics support'], ['Programs', 'Software'], ['Measured speed', 'Measured on this computer'], ['Weak points', 'Weak points'], ['Not known', 'Not known']];
const section = name => { const p = ('\n' + report).split('\n## ' + name + '\n')[1]; return p ? p.split('\n## ')[0].trim() : ''; };
function inline(el, s) { s.split(/(\*\*[^*]+\*\*|`[^`]+`)/).forEach(x => { const m = x.match(/^(\*\*|`)([\s\S]+)\1$/); if (!m) { el.append(x); return; } const b = document.createElement(m[1] === '`' ? 'code' : 'b'); b.textContent = m[2]; el.append(b); }); }
function show(el, text) {   // tables, lists and plain lines; never as HTML
  let t = null, u = null;
  for (const l of text.split('\n')) {
    if (/^\|/.test(l)) { u = null; if (/^\|[-:| ]+\|$/.test(l)) continue; const head = !t; if (!t) { t = document.createElement('table'); el.append(t); } const r = t.insertRow();
      l.replace(/^\|/, '').replace(/\|\s*$/, '').split('|').forEach(c => { const d = document.createElement(head ? 'th' : 'td'); inline(d, c.trim()); r.append(d); }); continue; }
    if (t && !l.trim()) { t = null; continue; } t = null;
    if (/^- /.test(l)) { if (!u) { u = document.createElement('ul'); el.append(u); } const i = document.createElement('li'); inline(i, l.slice(2)); u.append(i); continue; }
    u = null; if (l.trim()) { const d = document.createElement('div'); inline(d, l); el.append(d); }
  }
}
function say(who, text, from) { const n = $('none'); if (n) n.remove(); const d = document.createElement('div'); d.className = 'msg ' + who; if (from) { const f = document.createElement('span'); f.className = 'from'; f.textContent = from; d.append(f); } if (text) show(d, text); $('talk').append(d); $('talk').scrollTop = 1e9; return d; }
function quick() {
  $('quick').textContent = '';
  for (const [q, name] of topics) { const s = section(name).split('\n').filter(l => !/^For the AI:/.test(l)).join('\n').trim(); if (!s) continue;
    const b = document.createElement('button'); b.type = 'button'; b.textContent = q; b.onclick = () => { say('me', q); say('', s, 'From the scan'); }; $('quick').append(b); }
}

// ---- AI ----
const noPort = 'No local AI program found on this computer.';
const noModel = noPort + ' Start Ollama, LM Studio or llama.cpp and press "Look again". The buttons above work without a model.';
function fill(r, want) {
  const m = $('model'), before = m.value; m.textContent = '';
  if (r.error) { state(r.error); return; }
  for (const x of r.ok) { const o = document.createElement('option'); o.value = JSON.stringify([x.url, x.model, !!x.locked]); o.textContent = 'Port ' + x.port + ' · ' + (x.locked ? 'needs a key' : x.model.split(/[\\/]/).pop()) + ' (' + x.server + ')'; m.append(o); }
  if (!r.ok.length) { const o = document.createElement('option'); o.value = ''; o.textContent = 'none found'; m.append(o); state(noPort); return; }
  const all = [...m.options], pick = all.find(o => want && JSON.parse(o.value)[0] === want) || all.find(o => o.value === before) || all.find(o => !JSON.parse(o.value)[2]) || all[0];
  m.value = pick.value; if ($('state').textContent === noPort) state('');
}
const looking = 'Looking for local AI programs ...';
async function look() { $('again').disabled = true; if (!$('state').textContent) state(looking); const r = await api.models(); $('again').disabled = false; if ($('state').textContent === looking) state(''); fill(r); }
$('again').onclick = look; $('own').onclick = () => { $('ownform').hidden = !$('ownform').hidden; };
$('model').onchange = () => { const c = chosen(); if (c && c[2]) needKey(c[0]); else { $('ownform').hidden = true; state(''); } };
$('ownform').onsubmit = async e => {
  e.preventDefault(); const url = $('url').value.trim(); let want = url; try { want = new URL(url).origin; } catch { }
  const r = await api.custom({ url, key: $('key').value }); $('key').value = ''; fill(r, want); if (r.error) return;
  const c = chosen(); if (!c || c[0] !== want) state('No model server answered at that address.'); else if (c[2]) state('That key was not accepted.'); else { $('ownform').hidden = true; state('Connected on port ' + portOf(want)); }
};
api.onPiece(t => { if (open) { open.text += t; open.body.textContent = open.text; $('talk').scrollTop = 1e9; } });
$('form').onsubmit = async e => {
  e.preventDefault(); if (busy) { api.stop(); return; }
  const q = $('q').value.trim(); if (!q) return;
  if (!report) { say('bad', 'Scan the computer first.'); return; }
  const c = chosen(); if (!c) { say('bad', noModel); return; } if (c[2]) { needKey(c[0]); return; }
  const [url, model] = c; $('q').value = ''; say('me', q); history.push({ role: 'user', content: q });
  const d = say('', '', 'Answer by ' + model.split(/[\\/]/).pop()), body = document.createElement('div'); body.textContent = 'Thinking ...'; d.append(body); open = { text: '', body }; busy = true; $('send').textContent = 'Stop'; $('scan').disabled = $('up').disabled = true; $('talk').setAttribute('aria-live', 'off');
  const r = await api.ask({ url, model, history }); const text = r.ok || open.text; open = null; busy = false; $('send').textContent = 'Ask'; $('scan').disabled = $('up').disabled = false; $('talk').setAttribute('aria-live', 'polite');
  if (r.error || !text) { d.classList.add('bad'); body.textContent = r.error || 'No answer.'; history.pop(); return; }
  body.textContent = ''; show(body, text); history.push({ role: 'assistant', content: text }); $('talk').scrollTop = 1e9;
};
