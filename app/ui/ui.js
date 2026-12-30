'use strict';
const $ = id => document.getElementById(id), api = window.blueprint;
let report = '', history = [], open = null, busy = false;
const state = t => { $('state').textContent = t; $('state').hidden = !t; };
function tab(ask) { $('hello').hidden = ask || !!report; $('plan').hidden = ask || !report; $('ask').hidden = !ask; $('tab-plan').classList.toggle('on', !ask); $('tab-ask').classList.toggle('on', ask); if (ask) look(); }
$('tab-plan').onclick = () => tab(false); $('tab-ask').onclick = () => tab(true);

async function scan() {
  for (const b of ['scan', 'scan2']) $(b).disabled = true; state('Reading this computer ...');
  const r = await api.scan($('up').checked);
  for (const b of ['scan', 'scan2']) $(b).disabled = false;
  if (r.error) { state('The scan failed: ' + r.error); return; }
  history = []; $('talk').textContent = ''; $('ram').disabled = false; take(r.ok); tab(!$('ask').hidden); $('pdf').disabled = false; $('scan').textContent = 'Scan again'; state('Scanned just now');
}
function take(x) { report = x.report; $('page').src = x.url; quick(); }
$('up').checked = localStorage.getItem('upgrade') !== 'off';
$('up').onchange = () => { localStorage.setItem('upgrade', $('up').checked ? 'on' : 'off'); scan(); };
async function test(b, wait, f) { if (busy) return; if (!report) { state('Scan the computer first.'); return; } busy = true; $(b).disabled = $('send').disabled = $('scan').disabled = $('up').disabled = true; state(wait); const r = await f(); busy = false; $(b).disabled = $('send').disabled = $('scan').disabled = $('up').disabled = false; if (r.error) state('No result: ' + r.error); else { take(r.ok); state(r.ok.text); } }
$('ram').onclick = () => test('ram', 'Testing the RAM for 2 seconds ...', api.ram);
$('speed').onclick = () => { if (!$('model').value) { state('No model program was found.'); return; } const [url, model] = JSON.parse($('model').value); test('speed', 'Testing the model, up to 2 minutes ...', () => api.speed({ url, model })); };
$('scan').onclick = $('scan2').onclick = scan;
api.version().then(v => { $('ver').textContent = 'Version ' + v + ', always offline'; });
$('pdf').onclick = async () => { $('pdf').disabled = true; state('Making the PDF ...'); const r = await api.pdf(); $('pdf').disabled = false; state(r.error ? 'No PDF: ' + r.error : r.ok ? 'Saved ' + r.ok : ''); };

// ---- answers straight from the scan, without any AI ----
const topics = [['What can I upgrade?', 'What you can upgrade'], ['Which models fit?', 'Which AI models it can run (estimates)'], ['What is free?', 'Slots and ports: used and free'], ['Health', 'Health'], ['Measured speed', 'Measured on this computer'], ['Weak points', 'Weak points'], ['Not known', 'Not known']];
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
function fill(r) {
  const m = $('model'); m.textContent = '';
  if (r.error) { state(r.error); return; }
  for (const x of r.ok) { const o = document.createElement('option'); o.value = JSON.stringify([x.url, x.model]); o.textContent = x.model.split(/[\\/]/).pop() + ' (' + x.server + ')'; m.append(o); }
  if (!r.ok.length) { const o = document.createElement('option'); o.value = ''; o.textContent = 'none found'; m.append(o); }
}
async function look() { fill(await api.models()); }
$('again').onclick = look; $('own').onclick = () => { $('ownform').hidden = !$('ownform').hidden; };
$('ownform').onsubmit = async e => { e.preventDefault(); const r = await api.custom({ url: $('url').value.trim(), key: $('key').value }); $('key').value = ''; fill(r); if (!r.error) $('ownform').hidden = true; };
api.onPiece(t => { if (open) { open.text += t; open.body.textContent = open.text; $('talk').scrollTop = 1e9; } });
$('form').onsubmit = async e => {
  e.preventDefault(); if (busy) { api.stop(); return; }
  const q = $('q').value.trim(); if (!q) return;
  if (!report) { say('bad', 'Scan the computer first.'); return; }
  if (!$('model').value) { say('bad', 'No model program was found on this computer. Start Ollama, LM Studio or llama.cpp and press "Look again". The buttons above work without one.'); return; }
  const [url, model] = JSON.parse($('model').value); $('q').value = ''; say('me', q); history.push({ role: 'user', content: q });
  const d = say('', '', 'Answer by ' + model.split(/[\\/]/).pop()), body = document.createElement('div'); body.textContent = 'Thinking ...'; d.append(body); open = { text: '', body }; busy = true; $('send').textContent = 'Stop';
  const r = await api.ask({ url, model, history }); const text = r.ok || open.text; open = null; busy = false; $('send').textContent = 'Ask';
  if (r.error || !text) { d.classList.add('bad'); body.textContent = r.error || 'No answer.'; history.pop(); return; }
  body.textContent = ''; show(body, text); history.push({ role: 'assistant', content: text }); $('talk').scrollTop = 1e9;
};
