import Lake
open Lake DSL
require LemmaScript from ".pdd-kit/vendor/LemmaScript"
package «pi-droid» where
  packagesDir := ".pdd-kit/vendor/LemmaScript/.lake/packages"

/-- TypeScript proved in place with LemmaScript. -/
@[default_target]
lean_lib Adb where
  srcDir := "src/adb"
  roots := #[`«action-repeats.def», `«action-repeats.proof»]

/-- A Lean model of PowerObservationTracker, replayed against the built TypeScript by proofs/replay-power.mjs. -/
@[default_target]
lean_lib Proofs where
  srcDir := "proofs"
  roots := #[`PowerTracker, `AxiomAudit]

@[default_target]
lean_exe «power-tracker» where
  srcDir := "proofs"
  root := `PowerTracker
