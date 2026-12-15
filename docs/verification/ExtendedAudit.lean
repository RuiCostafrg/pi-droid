def trailing (key : Bool) : List Bool → Nat
 | [] => 0
 | x :: xs => if x = key then 1 + trailing key xs else 0
def detected (window threshold : Nat) (key : Bool) (newestFirst : List Bool) : Bool :=
 decide (threshold ≤ trailing key (newestFirst.take window))
theorem trailing_bound (key : Bool) (xs : List Bool) : trailing key xs ≤ xs.length := by
 induction xs with
 | nil => simp [trailing]
 | cons x xs ih =>
   simp only [trailing, List.length_cons]
   split <;> omega
theorem no_too_short_run (w t : Nat) (key : Bool) (xs : List Bool) (h : xs.length < t) : detected w t key xs = false := by
 have b := trailing_bound key (xs.take w)
 have l : (xs.take w).length ≤ xs.length := by simpa only [List.length_take] using (Nat.min_le_right w xs.length)
 simp [detected, show ¬ t ≤ trailing key (xs.take w) by omega]
example : detected 3 3 true [true, false, true] = false ∧ detected 3 3 true [true,true,true] = true := by decide
