/**
 * Colour-contrast guard (regression test for the "harsh colours" feedback).
 *
 * Parses the :root CSS custom properties straight out of index.html and
 * asserts WCAG 2.1 contrast ratios for every text/accent colour against the
 * two dark backgrounds. If anyone re-introduces the harsh palette, this
 * fails the build.
 *
 * Run: node --test tests/theme-contrast.test.mjs
 */
import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const HTML = readFileSync(
  fileURLToPath(new URL("../index.html", import.meta.url)),
  "utf8",
);

/** Pull `--name:#hex` values from the first :root block. */
function cssVars() {
  const block = HTML.match(/:root\{([^}]*)\}/);
  assert.ok(block, "index.html must contain a :root block");
  const vars = {};
  for (const m of block[1].matchAll(/(--[a-z0-9]+):\s*(#[0-9a-fA-F]{6})/g)) {
    vars[m[1]] = m[2];
  }
  return vars;
}

/** sRGB hex -> relative luminance (WCAG 2.1 definition). */
function luminance(hex) {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const c = parseInt(hex.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** WCAG contrast ratio between two hex colours (1..21). */
function contrast(a, b) {
  const [l1, l2] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (l1 + 0.05) / (l2 + 0.05);
}

test(":root defines the background and theme colours", () => {
  const vars = cssVars();
  for (const name of ["--bg0", "--bg1", "--txt", "--dim", "--gold", "--red", "--grn", "--blu", "--food"]) {
    assert.ok(vars[name], `missing CSS variable ${name}`);
  }
});

// Body text on the page background: WCAG AA for normal text.
test("primary text --txt passes AA (>= 4.5) on --bg0 and --bg1", () => {
  const vars = cssVars();
  assert.ok(contrast(vars["--txt"], vars["--bg0"]) >= 4.5);
  assert.ok(contrast(vars["--txt"], vars["--bg1"]) >= 4.5);
});

// Secondary/dimmed text is still body-size, so it must also meet AA.
test("dimmed text --dim passes AA (>= 4.5) on --bg0 and --bg1", () => {
  const vars = cssVars();
  assert.ok(contrast(vars["--dim"], vars["--bg0"]) >= 4.5);
  assert.ok(contrast(vars["--dim"], vars["--bg1"]) >= 4.5);
});

// Accents are used at large/bold sizes on dark panels: WCAG AA large (>= 3).
for (const [name, label] of [
  ["--gold", "gold"],
  ["--red", "red"],
  ["--grn", "green"],
  ["--blu", "blue"],
  ["--food", "food"],
]) {
  test(`accent ${label} passes AA-large (>= 3) on --bg0`, () => {
    const vars = cssVars();
    assert.ok(contrast(vars[name], vars["--bg0"]) >= 3);
  });
}

// Guard against the specific regression: no text colour may be near-white
// on a light panel or near-black on the dark background (invisible text).
test("no theme colour is effectively invisible on the dark background", () => {
  const vars = cssVars();
  for (const [name, hex] of Object.entries(vars)) {
    // Backgrounds and decorative border colours are not text.
    if (name.startsWith("--bg") || name === "--line") continue;
    assert.ok(
      contrast(hex, vars["--bg0"]) >= 2,
      `${name} (${hex}) is nearly invisible on --bg0`,
    );
  }
});
