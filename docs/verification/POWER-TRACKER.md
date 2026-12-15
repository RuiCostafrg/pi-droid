# Power observer: arbitrary-history safety

Reviewed main commit: `611a563ff605fb6ce8f5c958fe5f6f8e7df43680`. This model follows the evaluation order of `PowerObservationTracker.add` and `transportLost` in `src/adb/power-observation.ts`.

Lean proves that for any finite history, a sampled result requires reaching the target elapsed time and a certificate that **every retained sample** passed the ordered same-boot, nondecreasing clock, strict gap, asleep, and wake-lock checks. It also proves that an already terminal observation cannot be changed by any later samples or transport loss, for an arbitrary continuation. Transport loss before terminal success cannot create a success. These are symbolic theorems over modeled inputs, not bounded enumeration.

The locally reproduced parity check compared 117,649 three-event histories against the unmodified TypeScript tracker class, using Lean as the executable oracle. It checks outcome, reason and retained sample count; it does not check all telemetry fields. The model uses natural boot clocks, symbolic boot IDs and recognized wake states; TypeScript numeric specials, parsing, sample scheduling, ADB, and live wake-lock or app-work claims are out of scope. The differential does not establish full source-to-model equivalence.

```sh
lean docs/verification/PowerTracker.lean
node --experimental-transform-types docs/verification/replay-power.mjs
```

Checked with Lean 4.35.0 and Node 24.24.0.
