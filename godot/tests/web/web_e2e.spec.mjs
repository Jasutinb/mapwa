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

async function waitForVerify(page, fn, arg = undefined, timeout = 45_000) {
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

async function focusInputMode(page, isMobile) {
  const box = await page.locator('#canvas').boundingBox();
  expect(box && box.width > 300 && box.height > 200).toBeTruthy();
  if (isMobile) {
    await page.touchscreen.tap(box.x + box.width * 0.5, box.y + box.height * 0.5);
    return waitForVerify(page, (s) => s.touch_visible === true);
  }
  await page.mouse.click(box.x + box.width * 0.5, box.y + box.height * 0.5);
  return page.evaluate(() => window.__mapwaVerify);
}

async function interact(page, isMobile, state) {
  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.act);
  } else {
    await page.keyboard.press('KeyE');
  }
}

async function dismissDialogue(page, isMobile, state) {
  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.cancel);
  } else {
    await page.keyboard.press('Escape');
  }
  return waitForVerify(page, (s) => s.dialogue_open === false);
}

test('boots WebGL home scene and toggles modals cleanly', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1`);
  let state = await waitForVerify(page, (s) => s.location === 'home');
  expect(state.day).toBe(1);
  expect(state.energy).toBe(100);

  state = await focusInputMode(page, isMobile);
  await page.screenshot({ path: path.join(buildDir, `web-verify-home-${testInfo.project.name}.png`) });

  if (isMobile) {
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

test('answers Classroom 101 multi-course 3D whiteboard end-to-end in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=classroom&admitted=1&near=whiteboard`);
  let state = await waitForVerify(
    page,
    (s) => s.location === 'classroom' && s.nearby === 'whiteboard' && s.ambient_prompt.length > 0,
  );
  expect(state.board_camera_active).toBe(false);
  expect(state.player_camera_active).toBe(true);

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);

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

test('answers Chemistry Lab single-course 3D whiteboard without top pills', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=chemistry_lab&admitted=1&near=whiteboard`);
  let state = await waitForVerify(
    page,
    (s) => s.location === 'chemistry_lab' && s.nearby === 'whiteboard' && s.ambient_prompt.length > 0,
  );

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);

  state = await waitForVerify(
    page,
    (s) => s.whiteboard_open === true && s.board_camera_active === true,
  );
  await page.waitForTimeout(450);
  state = await page.evaluate(() => window.__mapwaVerify);

  expect(state.whiteboard_course).toBe('chemistry');
  expect(state.ui.tabs.length).toBe(0);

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
    (s) => s.whiteboard_answered === true && s.xp.science === 5,
  );
  expect(state.whiteboard_check_text).toBe('Next');

  await page.screenshot({
    path: path.join(buildDir, `web-verify-chemlab-${testInfo.project.name}.png`),
  });

  if (isMobile) {
    await tapOrClick(page, true, state, state.ui.close);
  } else {
    await page.keyboard.press('Escape');
  }
  state = await waitForVerify(
    page,
    (s) => s.whiteboard_open === false && s.player_camera_active === true,
  );
  expect(errors).toEqual([]);
});

test('campus gate guard denies unadmitted student in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=campus&near=guard`);
  let state = await waitForVerify(page, (s) => s.location === 'campus' && s.nearby === 'guard');
  expect(state.can_enter_campus).toBe(false);

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);
  state = await waitForVerify(page, (s) => s.dialogue_open === true);
  expect(state.dialogue_text).toContain('Admin Office');
  expect(state.can_enter_campus).toBe(false);
  await dismissDialogue(page, isMobile, state);
  expect(errors).toEqual([]);
});

test('admin attendant issues temporary campus pass in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=campus&near=admin`);
  let state = await waitForVerify(page, (s) => s.location === 'campus' && s.nearby === 'admin');
  expect(state.can_enter_campus).toBe(false);

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);
  state = await waitForVerify(page, (s) => s.dialogue_open === true && s.can_enter_campus === true);
  await dismissDialogue(page, isMobile, state);
  expect(errors).toEqual([]);
});

test('runs cafeteria meal and library quiet study actions in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  // Cafeteria meal: -₱50, +40 energy, +5 finance XP.
  await page.goto(`${server.baseURL}/index.html?verify=1&room=cafeteria&admitted=1&near=vendor&energy=60&money=100`);
  let state = await waitForVerify(page, (s) => s.location === 'cafeteria' && s.nearby === 'buy_meal');
  expect(state.energy).toBe(60);
  expect(state.money).toBe(100);

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);
  state = await waitForVerify(
    page,
    (s) => s.dialogue_open === true && s.energy === 100 && s.money === 50 && s.xp.finance === 5,
  );
  await dismissDialogue(page, isMobile, state);

  // Library quiet study: -10 energy, +10 academics XP, +5 discipline XP, no classroom whiteboard.
  await page.goto(`${server.baseURL}/index.html?verify=1&room=library&admitted=1&near=study`);
  state = await waitForVerify(page, (s) => s.location === 'library' && s.nearby === 'library_study');
  expect(state.has_whiteboard).toBe(false);

  state = await focusInputMode(page, isMobile);
  await interact(page, isMobile, state);
  state = await waitForVerify(
    page,
    (s) => s.dialogue_open === true && s.energy === 90 && s.xp.academics === 10 && s.xp.discipline === 5,
  );
  await dismissDialogue(page, isMobile, state);
  expect(errors).toEqual([]);
});

test('confirms and cancels home sleep day transition in WebGL', async ({ page }, testInfo) => {
  const isMobile = testInfo.project.name === 'mobile';
  const errors = attachErrorGuards(page);

  await page.goto(`${server.baseURL}/index.html?verify=1&room=home&near=bed&energy=55`);
  let state = await waitForVerify(page, (s) => s.location === 'home' && s.nearby === 'sleep');
  expect(state.day).toBe(1);
  expect(state.energy).toBe(55);

  state = await focusInputMode(page, isMobile);

  // Open sleep confirmation and cancel -> stays Day 1 with unchanged energy.
  await interact(page, isMobile, state);
  state = await waitForVerify(page, (s) => s.dialogue_open === true && s.confirmation_open === true);
  state = await dismissDialogue(page, isMobile, state);
  expect(state.day).toBe(1);
  expect(state.energy).toBe(55);

  // Wait for 0.18s interaction lockout to clear, then open sleep confirmation and accept.
  await page.waitForTimeout(260);
  await interact(page, isMobile, state);
  state = await waitForVerify(page, (s) => s.dialogue_open === true && s.confirmation_open === true);
  await page.waitForTimeout(260);
  await interact(page, isMobile, state);

  state = await waitForVerify(
    page,
    (s) => s.day === 2 && s.energy === 100 && s.xp.health === 10 && s.dialogue_open === true,
  );
  expect(state.dialogue_text).toContain('Day 2');
  await dismissDialogue(page, isMobile, state);
  expect(errors).toEqual([]);
});
