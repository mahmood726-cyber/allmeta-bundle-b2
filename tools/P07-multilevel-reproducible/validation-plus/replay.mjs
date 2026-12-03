// Archive wrapper for the candidate's original and extras runCorpus contracts.
// Original adapters, pins, engines and reference values are loaded from app/.
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import assert from 'node:assert/strict';
import {fileURLToPath} from 'node:url';
import {createRequire} from 'node:module';
const require = createRequire(import.meta.url);
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const app = path.join(root, 'app');
const port = Number(process.env.REPLAY_PORT || 8000);
const origin = `http://127.0.0.1:${port}`;
const errors = [], missing = [], external = [];
const server = http.createServer((req, res) => {
  const target = path.resolve(app, '.' + decodeURIComponent(new URL(req.url, origin).pathname));
  if (!target.startsWith(app + path.sep)) {res.writeHead(403); res.end(); return;}
  if (!fs.existsSync(target) || !fs.statSync(target).isFile()) {
    missing.push(path.relative(app, target).replaceAll('\\', '/'));
    res.writeHead(404); res.end(); return;
  }
  res.setHeader('Content-Type', ({'.html':'text/html', '.js':'text/javascript',
    '.mjs':'text/javascript', '.css':'text/css', '.json':'application/json',
    '.wasm':'application/wasm'})[path.extname(target)] || 'application/octet-stream');
  res.end(fs.readFileSync(target));
});
let browser;
const watchdog = setTimeout(() => {console.error('FAIL: replay exceeded 35 minutes'); process.exit(1);}, 2100000);
try {
  await new Promise((resolve, reject) => {server.once('error', reject); server.listen(port, '127.0.0.1', resolve);});
  browser = await chromium.launch({channel:'chrome', headless:true,
    args:['--disable-background-networking', '--disable-component-update', '--no-first-run']});
  const context = await browser.newContext({serviceWorkers:'block', viewport:{width:1280,height:900}});
  await context.route('**/*', route => {
    if (new URL(route.request().url()).origin === origin) return route.continue();
    external.push(route.request().url()); return route.abort();
  });
  const page = await context.newPage();
  page.setDefaultTimeout(30000);
  page.on('pageerror', error => errors.push(String(error)));
  await page.goto(origin + '/multilevel-ma/index.html');
  await page.waitForFunction(() => window.AlmMultilevelValidation && window.AlmMultilevelPlusValidation);
  const before = await page.locator('#src').inputValue();
  const navigation = await page.evaluate(() => ({href:location.href,state:history.state,length:history.length}));
  const original = await page.evaluate(() => AlmMultilevelValidation.runCorpus());
  console.log('ORIGINAL REPLAY ' + original.passed + '/' + original.checks);
  assert.equal(original.checks, 528); assert.equal(original.passed, 528); assert.deepEqual(original.failed, []);
  const extras = await page.evaluate(() => AlmMultilevelPlusValidation.runCorpus());
  console.log('EXTRAS REPLAY ' + extras.passed + '/' + extras.checks);
  const report = {original, extras, browser:browser.version(), errors, missing, external};
  fs.mkdirSync(path.join(root, 'rerun'), {recursive:true});
  fs.writeFileSync(path.join(root, 'rerun/replay-plus.json'), JSON.stringify(report,null,2)+'\n');
  assert.equal(extras.checks, 10749); assert.equal(extras.passed, 10749); assert.deepEqual(extras.failed, []);
  assert.match(await page.locator('#alm-plus-validate [role=status]').innerText(), /10749\/10749 passed; 0 failed/);
  assert.equal((await page.locator('#alm-plus-validate h2').textContent()).replace(/\s+/g, ' ').trim(), 'Validate the extras in R');
  assert.equal(await page.locator('#src').inputValue(), before);
  assert.deepEqual(await page.evaluate(() => ({href:location.href,state:history.state,length:history.length})), navigation);
  assert.deepEqual(errors, []); assert.deepEqual(external, []);
  assert.deepEqual([...new Set(missing)].filter(p => p !== 'favicon.ico'), []);
  console.log('REPLAY PASS: 528/528 original; 10749/10749 extras; no page errors or missing/external requests.');
} finally {
  clearTimeout(watchdog);
  if (browser) await browser.close();
  await new Promise(resolve => server.close(resolve));
}
