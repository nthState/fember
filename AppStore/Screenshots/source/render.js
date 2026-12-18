// Renders screens.html into App Store sized PNGs.
//
//   node render.js            (needs Playwright; see ../README.md)
//
// Set INTER_DIR to a folder of Inter .woff2 files (from @fontsource/inter) to stand in for
// San Francisco on a machine that doesn't have it. On a Mac, Chromium uses the real thing.
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

const OUT = path.join(__dirname, '..');
const FOLDERS = { phone: 'iPhone-6.9in-1320x2868', pad: 'iPad-13in-2064x2752' };

(async () => {
  const browser = await chromium.launch({ args: ['--allow-file-access-from-files'] });
  const page = await browser.newPage({ deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(__dirname, 'screens.html'));

  if (process.env.INTER_DIR) {
    const rules = [400, 500, 600, 700].map(w =>
      `@font-face{font-family:"Inter";font-weight:${w};src:url("file://${path.join(process.env.INTER_DIR, `inter-latin-${w}-normal.woff2`)}")}`).join('\n');
    await page.addStyleTag({ content: rules });
  }

  const screens = await page.evaluate(() => Object.keys(window.SCREEN_FILES));
  const files = await page.evaluate(() => window.SCREEN_FILES);
  const canvases = await page.evaluate(() => window.DEVICE_CANVAS);

  for (const device of Object.keys(FOLDERS)) {
    const dir = path.join(OUT, FOLDERS[device]);
    fs.mkdirSync(dir, { recursive: true });
    const [w, h] = canvases[device];
    await page.setViewportSize({ width: w, height: h });
    for (const name of screens) {
      await page.evaluate(([d, n]) => window.render(d, n), [device, name]);
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(150);
      const file = path.join(dir, files[name] + '.png');
      await page.screenshot({ path: file, clip: { x: 0, y: 0, width: w, height: h } });
      console.log('wrote', path.relative(OUT, file));
    }
  }
  await browser.close();
})();
