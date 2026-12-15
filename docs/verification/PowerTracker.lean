inductive Wake where | asleep | awake | unknown deriving DecidableEq, BEq
structure Sample where
  boot : Nat
  time : Nat
  wake : Wake
  held : Bool
  deriving DecidableEq
inductive End where
 | sampled | transport | reboot | unknown | gap | awake | unlocked
 deriving DecidableEq
structure Obs where
  newestFirst : List Sample
  done : Option End
  deriving DecidableEq

def elapsed (xs : List Sample) : Nat :=
  match xs.head?, xs.getLast? with
  | some a, some b => a.time - b.time
  | _, _ => 0

def rejection (limit : Nat) (prev : Option Sample) (s : Sample) : Option End :=
  if prev.any (fun p => p.boot != s.boot) then some .reboot
  else if prev.any (fun p => s.time < p.time) || s.wake == .unknown then some .unknown
  else if (prev.map (fun p => s.time - p.time)).getD 0 >= limit then some .gap
  else if s.wake != .asleep then some .awake
  else if !s.held then some .unlocked
  else none

def step (target limit : Nat) (s : Obs) (x : Option Sample) : Obs :=
  match s.done, x with
  | some _, _ => s
  | none, none => {s with done := some .transport}
  | none, some a =>
    let rows := a :: s.newestFirst
    let bad := rejection limit s.newestFirst.head? a
    ⟨rows, if bad.isSome then bad else if target ≤ elapsed rows then some .sampled else none⟩

def certificate (limit : Nat) : List Sample → Prop
 | [] => True
 | a :: xs => rejection limit xs.head? a = none ∧ certificate limit xs

def invariant (target limit : Nat) (s : Obs) : Prop :=
 (s.done = none → certificate limit s.newestFirst) ∧
 (s.done = some .sampled → certificate limit s.newestFirst ∧ target ≤ elapsed s.newestFirst)

theorem no_rejection_claims_success (limit : Nat) (p : Option Sample) (a : Sample) :
 rejection limit p a ≠ some .sampled := by
 unfold rejection
 repeat' first | split | simp

theorem step_keeps (target limit : Nat) (s : Obs) (x : Option Sample)
    (ih : invariant target limit s) : invariant target limit (step target limit s x) := by
 obtain ⟨rows,status⟩ := s
 cases status with
 | some e => simpa [step] using ih
 | none =>
   have cert : certificate limit rows := ih.1 rfl
   cases x with
   | none => simp [step, invariant]
   | some a =>
     cases he : rejection limit rows.head? a with
     | some e =>
       have neq : e ≠ .sampled := by
         intro h
         exact no_rejection_claims_success limit rows.head? a (h ▸ he)
       simp [step, invariant, he, neq]
     | none =>
       by_cases good : target ≤ elapsed (a :: rows) <;>
         simp [step, invariant, he, good, certificate, cert]

def replay (target limit : Nat) (s : Obs) (xs : List (Option Sample)) : Obs :=
   xs.foldl (step target limit) s

theorem replay_keeps (target limit : Nat) (xs : List (Option Sample)) (s : Obs)
    (h : invariant target limit s) : invariant target limit (replay target limit s xs) := by
 induction xs generalizing s with
 | nil => exact h
 | cons x xs ih => exact ih _ (step_keeps target limit s x h)

theorem successful_replay_certificate (target limit : Nat) (xs : List (Option Sample))
    (h : (replay target limit ⟨[],none⟩ xs).done = some .sampled) :
    certificate limit (replay target limit ⟨[],none⟩ xs).newestFirst ∧
      target ≤ elapsed (replay target limit ⟨[],none⟩ xs).newestFirst :=
  (replay_keeps target limit xs ⟨[],none⟩ (by simp [invariant,certificate])).2 h

theorem terminal_replay_unchanged (target limit : Nat) (xs : List (Option Sample))
    (s : Obs) (e : End) (h : s.done = some e) : replay target limit s xs = s := by
 induction xs with
 | nil => rfl
 | cons x xs ih => simpa [replay, step, h] using ih
def testInputs : List (Option Sample) :=
 [none] ++ (List.range 2).flatMap (fun b =>
   ([0, 1, 2, 5] : List Nat).flatMap (fun t =>
    [Wake.asleep, .awake, .unknown].flatMap (fun w => [true,false].map (fun h => some ⟨b,t,w,h⟩))))
def resultLine (state : Obs) : String :=
 let o := match state.done with
  | none => "observing"
  | some .sampled => "sampled"
  | some .transport => "inconclusive transport-unavailable"
  | some .reboot => "inconclusive device-rebooted"
  | some .unknown => "inconclusive unknown-evidence"
  | some .gap => "inconclusive observation-gap"
  | some .awake => "interrupted screen-awake"
  | some .unlocked => "interrupted wake-lock-missing"
 s!"{o}:{state.newestFirst.length}"
def main : IO Unit := do
 for x in testInputs do
  for y in testInputs do
   for z in testInputs do
    IO.println (resultLine (replay 2 3 ⟨[], none⟩ [x,y,z]))
