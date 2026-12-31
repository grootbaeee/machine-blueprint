// Automatic test, started only when BLUEPRINT_TEST names a folder: clicks through the app and saves pictures.
const fs = require('fs'), path = require('path'); const { app } = require('electron');
module.exports = async ({ win, testDir, pdf }) => {
  const js = c => win.webContents.executeJavaScript(c), wait = ms => new Promise(r => setTimeout(r, ms)), log = [];
  const pic = async n => { try { fs.writeFileSync(path.join(testDir, n + '.png'), (await win.webContents.capturePage()).toPNG()); } catch (e) { log.push('no picture ' + n + ': ' + e.message); } };   // some test machines have no real screen
  win.webContents.on('console-message', e => log.push('console: ' + (e.message || '')));
  try {
    win.showInactive(); await wait(400); await pic('1-start');
    await js("document.getElementById('scan2').click()"); for (let i = 0; i < 480 && await js("document.getElementById('pdf').disabled"); i++) await wait(250);
    await wait(900); await pic('2-blueprint'); log.push('version: ' + await js("document.getElementById('ver').textContent")); log.push('packed: ' + app.isPackaged); log.push('state: ' + await js("document.getElementById('state').textContent"));
    const page = win.webContents.mainFrame.framesInSubtree.find(f => f !== win.webContents.mainFrame);
    log.push('drawing: ' + await page.executeJavaScript("document.querySelector('.draw svg') ? 'yes' : 'no, plain boxes'")); await page.executeJavaScript("document.querySelector('.draw') && document.querySelector('.draw').scrollIntoView()"); await wait(400); await pic('2b-drawing');
    const d = await pdf(); fs.writeFileSync(path.join(testDir, 'app.pdf'), d); log.push('pdf bytes: ' + d.length);
    await js("document.getElementById('tab-ask').click()"); for (let i = 0; i < 60 && !await js("[...document.getElementById('model').options].some(o=>o.textContent)"); i++) await wait(250); await wait(1900); log.push('models: ' + await js("[...document.getElementById('model').options].map(o=>o.textContent).join(', ')"));
    log.push('buttons: ' + await js("[...document.querySelectorAll('#quick button')].map(b=>b.textContent).join(', ')"));
    await js("document.querySelector('#quick button').click()"); await wait(300); await pic('3-upgrade'); const {nativeTheme}=require('electron'); nativeTheme.themeSource='dark'; await wait(300); await pic('5-dark'); nativeTheme.themeSource='light';
    const st = () => js("document.getElementById('state').textContent"), idle = async b => { await wait(200); for (let i = 0; i < 100 && await js(`document.getElementById('${b}').disabled`); i++) await wait(200); };
    await js("document.getElementById('ram').click()"); await idle('ram'); log.push('ram button works: ' + /^RAM: [0-9.]+ GB/.test(await st())); log.push('ram says: ' + await st());
    await js("document.getElementById('speed').click()"); await idle('speed'); log.push('speed: ' + await st());
    log.push('measured in report: ' + await js("section('Measured on this computer').split('\\n').length") + ' lines');
    await js("document.getElementById('up').click()"); await wait(300); await idle('scan'); log.push('upgrade off: ' + (await js("section('What you can upgrade')") === '')); await js("document.getElementById('up').click()"); await wait(300); await idle('scan'); log.push('upgrade on: ' + (await js("section('What you can upgrade')") !== ''));
    if (process.env.BLUEPRINT_ASK) { await js("document.getElementById('q').value=" + JSON.stringify(process.env.BLUEPRINT_ASK) + ";document.getElementById('form').requestSubmit()"); await wait(500);
      for (let i = 0; i < 100 && await js("document.getElementById('send').textContent=='Stop'"); i++) await wait(300); await pic('4-ask'); log.push('answer: ' + await js("document.querySelector('#talk .msg:last-child').innerText")); }
  } catch (e) { log.push('ERROR ' + e.stack); }
  fs.writeFileSync(path.join(testDir, 'log.txt'), log.join('\n') + '\n'); app.quit();
};
