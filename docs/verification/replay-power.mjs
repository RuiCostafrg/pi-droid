import assert from "node:assert/strict";
import { readFileSync, mkdtempSync, writeFileSync, rmSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const dir = mkdtempSync(join(tmpdir(),"pi-power-replay-"));
try {
  const full = readFileSync("src/adb/power-observation.ts","utf8");
  const marker = "export class PowerObservationTracker";
  const pos = full.indexOf(marker);
  assert.ok(pos >= 0);
  // Evaluate the class source verbatim; omit imports/ADB helpers, which it does not call.
  const path = join(dir,"tracker.ts");
  writeFileSync(path,full.slice(pos));
  const {PowerObservationTracker} = await import(pathToFileURL(path));
  const nativeInputs = [null];
  for (const bootId of ["0","1"])
    for (const bootSeconds of [0,1,2,5])
      for (const wakefulness of ["Asleep","Awake","unknown"])
        for (const partialWakeLockHeld of [true,false])
          nativeInputs.push({bootId,bootSeconds,wakefulness,partialWakeLockHeld});
  const expect = execFileSync(process.env.LEAN ?? "lean",["--run","docs/verification/PowerTracker.lean"],{encoding:"utf8",maxBuffer:16*1024*1024}).trimEnd().split("\n");
  let i = 0;
  for (const x of nativeInputs) for (const y of nativeInputs) for (const z of nativeInputs) {
    const tracker = new PowerObservationTracker(2,3);
    let s;
    for (const a of [x,y,z]) s = a ? tracker.add(a) : tracker.transportLost();
    const actual = s.outcome + (s.reason ? " "+s.reason : "") + ":" + s.samples.length;
    assert.equal(actual,expect[i++]);
  }
  assert.equal(i,expect.length);
  console.log(i+" Lean/TypeScript replay traces matched");
} finally { rmSync(dir,{recursive:true,force:true}); }
