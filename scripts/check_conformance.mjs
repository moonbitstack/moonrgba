// Live conformance check against `colorjs.io` across CSS Color 4 syntax
// parsing and color-space conversions using the compiled MoonBit JS module.
import assert from "node:assert/strict";
import Color from "colorjs.io";
import { facts } from "../_build/js/debug/build/examples/browser/browser.js";

const CASES = [
  "#0891b2",
  "rebeccapurple",
  "rgb(255 128 64 / 0.5)",
  "hsl(210 80% 45%)",
  "hwb(120 20% 30%)",
  "lab(55% 40 -20)",
  "lch(65% 50 140)",
  "oklab(0.65 0.1 -0.08)",
  "oklch(0.7 0.15 240)",
  "color(display-p3 0.7 0.4 0.3)",
  "color(srgb-linear 0.2 0.4 0.6)",
  "color(a98-rgb 0.3 0.6 0.4)",
  "color(rec2020 0.35 0.35 0.35)",
  "color(xyz-d65 0.25 0.3 0.15)",
  "transparent",
];

function parseSpaceComponents(spaces, name) {
  const row = spaces.find((s) => s.space === name || s.code === name || s.id === name);
  if (!row) {
    throw new Error(`missing space ${name} in facts output`);
  }
  const nums =
    typeof row.value === "string"
      ? row.value.trim().split(/\s+/)
      : (row.components ?? row.values ?? [row.c0, row.c1, row.c2]);
  return nums.map((v) => (v === "none" ? 0 : Number(v)));
}

let checked = 0;
for (const css of CASES) {
  const res = JSON.parse(facts(css));
  assert.equal(res.ok, true, `moonrgba failed to decode ${css}`);
  const ref = new Color(css);
  const targetSpaces = ["srgb", "lab", "oklab"];
  for (const sp of targetSpaces) {
    const got = parseSpaceComponents(res.spaces, sp);
    const want = ref.to(sp).coords.map((c) => (c == null || Number.isNaN(c) ? 0 : c));
    for (let i = 0; i < 3; i++) {
      const diff = Math.abs(got[i] - want[i]);
      assert.ok(
        diff <= 1e-3,
        `${css} -> ${sp}[${i}]: got ${got[i]} vs colorjs.io ${want[i]} (diff=${diff})`
      );
    }
  }
  checked++;
}
console.log(`conformance: ${checked}/${CASES.length} CSS Color 4 cases matched colorjs.io`);
