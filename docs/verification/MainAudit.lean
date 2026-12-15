def budget (used limit elapsed deadline : Nat) : Bool := decide (used ≥ limit ∨ elapsed ≥ deadline)
theorem stepBoundary (limit elapsed deadline : Nat) : budget limit limit elapsed deadline = true := by simp [budget]
theorem clockBoundary (used limit deadline : Nat) : budget used limit deadline deadline = true := by simp [budget]
theorem beforeBoth (u l e d : Nat) (hs : u < l) (ht : e < d) : budget u l e d = false := by simp [budget, Nat.not_le_of_lt hs, Nat.not_le_of_lt ht]
example : budget 0 1 1 1 ≠ decide (0 > 1 ∨ 1 > 1) := by decide
