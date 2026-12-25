/**
 * E2E regression test for the streamlined order flow and the softened theme.
 *
 * Verifies on the real page:
 *   - the game boots with zero console errors and zero page errors;
 *   - picking a nation starts the game panel;
 *   - the streamlined "issue order, then one key resolves everything" loop
 *     works: end the turn with the Space hotkey and the turn number advances
 *     (the old build required more clicks through modal confirmations);
 *   - the softened theme is actually applied (no near-white/near-black text
 *     computed styles that would count as "harsh on the eyes").
 *
 * Run:  npx playwright test
 */
import { test, expect } from "@playwright/test";

test.describe("Zhanguo Qunxiong boot and streamlined turn loop", () => {
  let consoleErrors;
  let pageErrors;

  test.beforeEach(async ({ page }) => {
    consoleErrors = [];
    pageErrors = [];
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });
    page.on("pageerror", (err) => pageErrors.push(String(err)));
    await page.goto("/");
  });

  test("start screen renders the softened theme", async ({ page }) => {
    await expect(page.locator("#nationPick")).toBeVisible();

    // Theme colours applied to <body> must be the softened palette: body text
    // clearly readable against the dark background (not white-on-mid-grey).
    const theme = await page.evaluate(() => {
      const cs = getComputedStyle(document.body);
      return { color: cs.color, background: cs.backgroundColor };
    });
    expect(theme.background).toBe("rgb(14, 19, 24)"); // --bg0 #0e1318
    expect(theme.color).toBe("rgb(207, 216, 220)"); // --txt #cfd8dc
  });

  test("pick Qin, resolve a turn with Space, zero errors", async ({ page }) => {
    // The nation rows live in a scroll-clipped panel; dispatch a DOM click
    // instead of a viewport click so the test does not depend on scroll state.
    await page.evaluate(() => document.querySelector("#nationPick .nationRow").click());
    await expect(page.locator("#gamePanel")).toBeVisible();
    // The game opens the help modal on start; sim_layer.js deliberately skips
    // turn resolution while any .modal is open, so close it first.
    await page.evaluate(() => {
      document.querySelectorAll(".modal:not(.hidden)").forEach((m) => m.classList.add("hidden"));
    });

    // Streamlined flow: one keypress (Space) ends the turn 鈥?no modal clicks.
    const before = await page.locator("#turnNum").textContent();
    await page.keyboard.press("Space");
    await page.waitForFunction(
      (prev) => document.querySelector("#turnNum")?.textContent !== prev,
      before,
    );
    const after = await page.locator("#turnNum").textContent();
    expect(Number(after)).toBe(Number(before) + 1);

    expect(pageErrors, "uncaught page errors").toEqual([]);
    expect(consoleErrors, "console errors").toEqual([]);
  });

  test("end-turn button also advances the turn", async ({ page }) => {
    await page.evaluate(() => document.querySelector("#nationPick .nationRow").click());
    await expect(page.locator("#gamePanel")).toBeVisible();
    await page.evaluate(() => {
      document.querySelectorAll(".modal:not(.hidden)").forEach((m) => m.classList.add("hidden"));
    });

    const before = await page.locator("#turnNum").textContent();
    await page.locator("#btnEnd").click();
    await page.waitForFunction(
      (prev) => document.querySelector("#turnNum")?.textContent !== prev,
      before,
    );
    expect(pageErrors).toEqual([]);
  });
});

