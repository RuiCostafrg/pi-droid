# Proofs

## Repeated actions: proved in place

`trailingRepeats` in `src/adb/action-repeats.ts` counts how many of the newest actions equal the latest one.
`DefaultStuckDetector.recordAction` calls it to decide whether the agent is stuck in a loop. LemmaScript proves
the TypeScript itself, for every list of actions and key: the count is between 0 and the list's length, every entry
it counts equals the key, and the entry just before them does not.

The `//@` lines are comments, so the shipped JavaScript is the same function. Two things are trusted:

- LemmaScript's translation of the TypeScript to Lean.
- JavaScript's `===` on strings, which the Lean reads as string equality.

## Power observation: a model, replayed against the code

`PowerTracker.lean` models `PowerObservationTracker.add` and `transportLost` in `src/adb/power-observation.ts`.
Lean proves, for any history of samples and transport losses:

- A `sampled` result means the target time was reached and every kept sample passed the same-boot, clock,
  gap, asleep and wake-lock checks, in the code's order.
- Once a result is final, later samples or transport losses never change it.

The proof is about the model, not the TypeScript. `replay-power.mjs` runs the built tracker and the compiled model
on all 117,649 histories of three events, and compares the outcome, the reason and the number of samples kept.
Fractional or non-finite clocks, the `dumpsys` parser and ADB are outside the model.

## Run it

On Linux x64 or arm64 with Node 24.20 or later:

```sh
npm ci
npm run build
bash proofs/prove.sh
```

The script installs the pinned pdd-kit, LemmaScript and Lean, regenerates the Lean for the TypeScript and fails if it
changed, runs pdd-kit's LemmaScript trust gate, builds the power model and its axiom audit, and runs the replay. The
`pdd` CI job runs the same script.
