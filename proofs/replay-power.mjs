// Runs the built PowerObservationTracker and the proven Lean model on every history of three events drawn from 49
// (48 samples and a lost transport), and compares outcome, reason and retained sample count.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { PowerObservationTracker } from "../dist/adb/power-observation.js";

const model = fileURLToPath(new URL("../.lake/build/bin/power-tracker", import.meta.url));
const expected = execFileSync(model, { encoding: "utf8", maxBuffer: 1 << 24 }).trimEnd().split("\n");

// The same events, in the same order, as `testInputs` in PowerTracker.lean.
const events = [null];
for (const bootId of ["0", "1"])
  for (const bootSeconds of [0, 1, 2, 5])
    for (const wakefulness of ["Asleep", "Awake", "unknown"])
      for (const partialWakeLockHeld of [true, false])
        events.push({ bootId, bootSeconds, wakefulness, partialWakeLockHeld });

let i = 0;
for (const x of events) for (const y of events) for (const z of events) {
  const tracker = new PowerObservationTracker(2, 3);
  let state;
  for (const event of [x, y, z]) state = event ? tracker.add(event) : tracker.transportLost();
  const actual = `${state.outcome}${state.reason ? ` ${state.reason}` : ""}:${state.samples.length}`;
  assert.equal(actual, expected[i], `history ${JSON.stringify([x, y, z])}`);
  i++;
}
assert.equal(i, expected.length);
console.log(`PowerObservationTracker matched the proven model on ${i} histories`);
