import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { test, expect } from '@playwright/test';
import { startWebServer } from './serve_web.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const buildDir = path.resolve(__dirname, '../../build');

let server;

test.beforeAll(async () => {
  server = await startWebServer();
});

test.afterAll(async () => {
  if (server) {
    await server.close();
  }
});

function attachErrorGuards(page) {
  const errors = [];
  page.on('pageerror', (err) => errors.push(`pageerror: ${err.message}`));
  page.on('console', (msg) => {
    if (msg.type() === 'error') {
      errors.push(`console.error: ${msg.text()}`);
    }
  });
  page.on('response', (res) => {
    if (res.status() >= 400 && !res.url().endsWith('/favicon.ico')) {
      errors.push(`HTTP ${res.status()}: ${res.url()}`);
    }
  });
  return errors;
}

async function waitForVerify(page, fn, arg = undefined, timeout = 30_000) {
  await page.waitForFunction(
    ({ source, value }) => {
      const s = window.__mapwaVerify;
      if (!s || !s.ready) return false;
      const predicate = eval(`(${source})`);
      return Boolean(predicate(s, value));
    },
    { source: fn.toString(), value: arg },
    { timeout },
  );
  return page.evaluate(() => window.__mapwaVerify);
}

async function toScreenPoint(page, state, pt) {
  const box = await page.locator('#canvas').boundingBox();
  expect(box).not.toBeNull();
  const scale = Math.min(box.width / state.viewport.w, box.height / state.viewport.h);
  const drawW = state.viewport.w * scale;
  const drawH = state.viewport.h * scale;
  const offsetX = box.x + (box.width - drawW) * 0.5;
  const offsetY = box.y + (box.height - drawH) * 0.5;
  return {
    x: offsetX + pt.x * scale,
    y: offsetY + pt.y * scale,
  };
}

async function tapOrClick(page, isMobile, state, pt) {
  const screen = await toScreenPoint(page, state, pt);
  if (isMobile) {
    await page.touchscreen.tap(screen.x, screen.y);
  } else {
    await page.mouse.click(screen.x, screen.y);
  }
}

test('boots WebGL home scene and toggles modals cleanly', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1`);
  let state = await waitForVerify(page, (s) => s.location === 'home');
  expect(state.day).toBe(1);
  expect(state.energy).toBe(100);

  const box = await page.locator('#canvas').boundingBox();
  expect(box && box.width > 300 && box.height > 200).toBeTruthy();

  if (isMobile) {
    await page.touchscreen.tap(box.x + box.width * 0.5, box.y + box.height * 0.5);
    state = await waitForVerify(page, (s) => s.touch_visible === true);
    await page.screenshot({ path: path.join(buildDir, 'web-verify-home-mobile.png') });

    await tapOrClick(page, true, state, state.ui.planner);
    state = await waitForVerify(page, (s) => s.planner_open === true);
    await tapOrClick(page, true, state, state.ui.planner_close);
    state = await waitForVerify(page, (s) => s.planner_open === false);

    await tapOrClick(page, true, state, state.ui.inventory);
    state = await waitForVerify(page, (s) => s.inventory_open === true);
    await tapOrClick(page, true, state, state.ui.inventory_close);
    state = await waitForVerify(page, (s) => s.inventory_open === false);

    await tapOrClick(page, true, state, state.ui.menu);
    state = await waitForVerify(page, (s) => s.pause_open === true);
    await tapOrClick(page, true, state, state.ui.pause_resume);
    state = await waitForVerify(page, (s) => s.pause_open === false);
  } else {
    await page.mouse.click(box.x + box.width * 0.5, box.y + box.height * 0.5);
    await page.screenshot({ path: path.join(buildDir, 'web-verify-home-desktop.png') });

    await page.keyboard.press('KeyP');
    await waitForVerify(page, (s) => s.planner_open === true);
    await page.keyboard.press('Escape');
    await waitForVerify(page, (s) => s.planner_open === false);

    await page.keyboard.press('KeyI');
    await waitForVerify(page, (s) => s.inventory_open === true);
    await page.keyboard.press('Escape');
    await waitForVerify(page, (s) => s.inventory_open === false);

    await page.keyboard.press('Escape');
    await waitForVerify(page, (s) => s.pause_open === true);
    await page.keyboard.press('Escape');
    await waitForVerify(page, (s) => s.pause_open === false);
  }

  expect(errors).toEqual([]);
});

test('answers 3D classroom whiteboard end-to-end in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=classroom&admitted=1&near=whiteboard`);
  let state = await waitForVerify(
    page,
    (s) => s.location === 'classroom' && s.nearby === 'whiteboard' && s.ambient_prompt.length > 0,
  );
  expect(state.board_camera_active).toBe(false);
  expect(state.player_camera_active).toBe(true);

  const box = await page.locator('#canvas').boundingBox();
  if (isMobile) {
    await page.touchscreen.tap(box.x + box.width * 0.5, box.y + box.height * 0.5);
    state = await waitForVerify(page, (s) => s.touch_visible === true);
    await tapOrClick(page, true, state, state.ui.act);
  } else {
    await page.mouse.click(box.x + box.width * 0.5, box.y + box.height * 0.5);
    await page.keyboard.press('KeyE');
  }

  state = await waitForVerify(
    page,
    (s) => s.whiteboard_open === true && s.board_camera_active === true,
  );
  // Wait for smooth 0.25s BoardCamera glide to settle so projected 3D board coordinates are final.
  await page.waitForTimeout(450);
  state = await page.evaluate(() => window.__mapwaVerify);

  expect(state.player_camera_active).toBe(false);
  expect(state.whiteboard_selected).toBe(-1);
  expect(state.whiteboard_check_disabled).toBe(true);
  expect(state.whiteboard_check_text).toBe('Check');
  expect(state.whiteboard_next_visible).toBe(true);
  expect(state.correct_choice).toBeGreaterThanOrEqual(0);

  // Wrong answer -> hint shown, 0 XP, selection cleared, Check disabled.
  const wrongIdx = (state.correct_choice + 1) % 4;
  await tapOrClick(page, isMobile, state, state.ui.choices[wrongIdx]);
  state = await waitForVerify(page, (s, idx) => s.whiteboard_selected === idx, wrongIdx);
  expect(state.whiteboard_check_disabled).toBe(false);

  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.check);
  } else {
    await page.keyboard.press('Enter');
  }
  state = await waitForVerify(
    page,
    (s) => s.whiteboard_feedback.includes('Hint:') && s.whiteboard_selected === -1,
  );
  expect(state.xp.academics).toBe(0);
  expect(state.whiteboard_check_disabled).toBe(true);

  // Correct answer -> +5 XP, choices locked, primary action promoted to Next.
  const correctIdx = state.correct_choice;
  await tapOrClick(page, isMobile, state, state.ui.choices[correctIdx]);
  state = await waitForVerify(page, (s, idx) => s.whiteboard_selected === idx, correctIdx);

  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.check);
  } else {
    await page.keyboard.press('Enter');
  }
  state = await waitForVerify(
    page,
    (s) => s.whiteboard_answered === true && s.xp.academics === 5,
  );
  expect(state.whiteboard_check_text).toBe('Next');
  expect(state.whiteboard_next_visible).toBe(false);
  expect(state.whiteboard_feedback).toContain('+5 Academics XP');

  await page.screenshot({
    path: path.join(buildDir, `web-verify-whiteboard-${testInfo.project.name}.png`),
  });

  // Advance via promoted Next button / Enter -> fresh unanswered problem.
  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.check);
  } else {
    await page.keyboard.press('Enter');
  }
  state = await waitForVerify(
    page,
    (s) => s.whiteboard_answered === false && s.whiteboard_selected === -1,
  );
  expect(state.whiteboard_check_text).toBe('Check');
  expect(state.whiteboard_next_visible).toBe(true);

  // Switch subject pill to Math.
  expect(state.ui.tabs.length).toBe(3);
  await tapOrClick(page, isMobile, state, state.ui.tabs[1]);
  state = await waitForVerify(page, (s) => s.whiteboard_course === 'math');

  // Close whiteboard -> restores player camera cleanly.
  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.close);
  } else {
    await page.keyboard.press('Escape');
  }
  state = await waitForVerify(
    page,
    (s) => s.whiteboard_open === false && s.player_camera_active === true,
  );
  expect(state.board_camera_active).toBe(false);
  expect(errors).toEqual([]);
});
