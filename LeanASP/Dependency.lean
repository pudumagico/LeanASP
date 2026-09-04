import LeanASP.LoopFormulas

/-!
# The positive dependency graph, loops, and Lin–Zhao proper

`LeanASP/LoopFormulas.lean` proves Lin–Zhao in *unfounded-set* form: the loop
formulas of **all** `2^{|atoms|}` subsets characterise stability. The
translation is only useful once `L` is restricted to the **loops** of the
positive dependency graph, and that restriction is what this file supplies.

The construction is the standard terminal-SCC argument, done concretely:

* `depEdge P a b` — `a` depends positively on `b`.
* `reachProgram`, `reachIn P U x` — everything reachable from `x` along
  positive dependencies that stay inside `U`, computed as the least model of
  a positive program, so the machinery of `Theorems.lean` applies verbatim.
* `IsLoop P L` — `L` is nonempty and every atom of `L` reaches every other
  one without leaving `L`: a strongly connected set.
* `exists_loop_closed` — every nonempty `U` contains a loop that is closed
  under dependencies inside `U`. This is the terminal SCC, selected by
  maximising `absent` over the reachable sets.
* `stable_of_models_of_loops`, `stable_iff_models_and_loops'` — **only the
  loop formulas of loops are needed**.
* `stable_iff_sat_completion_loops` — with the completion, in formula form.
* `Program.loops`, `Program.loopFormulasOfLoops` — the executable version;
  `#guard` below shows the formula count dropping from `2^n` to the loops.
-/

namespace LeanASP

variable {α : Type} [DecidableEq α]

/-! ## The positive dependency graph. -/

/-- `a` depends positively on `b`: some rule with head `a` has `b` in its
    positive body. -/
def depEdge (P : Program α) (a b : α) : Prop := ∃ r ∈ P, r.head = a ∧ b ∈ r.pos

/-- Reachability inside `U`, as a positive program: the fact `x.` together
    with a rule `b ← a` for every dependency `a → b` that lands in `U`. -/
def reachProgram (P : Program α) (U : List α) (x : α) : Program α :=
  { head := x } ::
    P.flatMap fun r => (r.pos.filter (fun b => decide (b ∈ U))).map
      fun b => { head := b, pos := [r.head] }

/-- The atoms reachable from `x` without leaving `U` (`x` itself included). -/
def reachIn (P : Program α) (U : List α) (x : α) : List α :=
  leastModel (reachProgram P U x)

theorem mem_reachProgram {P : Program α} {U : List α} {x : α} {r' : Rule α} :
    r' ∈ reachProgram P U x ↔ r' = { head := x } ∨
      ∃ r ∈ P, ∃ b ∈ r.pos, b ∈ U ∧ r' = { head := b, pos := [r.head] } := by
  unfold reachProgram
  rw [List.mem_cons, List.mem_flatMap]
  constructor
  · rintro (h | ⟨r, hr, hmem⟩)
    · exact .inl h
    · rcases List.mem_map.mp hmem with ⟨b, hb, rfl⟩
      rcases List.mem_filter.mp hb with ⟨hbpos, hbU⟩
      exact .inr ⟨r, hr, b, hbpos, of_decide_eq_true hbU, rfl⟩
  · rintro (h | ⟨r, hr, b, hbpos, hbU, rfl⟩)
    · exact .inl h
    · exact .inr ⟨r, hr, List.mem_map.mpr
        ⟨b, List.mem_filter.mpr ⟨hbpos, decide_eq_true hbU⟩, rfl⟩⟩

theorem reachProgram_isPositive (P : Program α) (U : List α) (x : α) :
    (reachProgram P U x).isPositive := by
  intro r' hr'
  rcases mem_reachProgram.mp hr' with h | ⟨r, _, b, _, _, h⟩ <;> rw [h] <;> rfl

/-- Reachability is reflexive. -/
theorem mem_reachIn_self (P : Program α) (U : List α) (x : α) : x ∈ reachIn P U x :=
  leastModel_is_model (reachProgram P U x) { head := x }
    (mem_reachProgram.mpr (.inl rfl)) ⟨(fun p hp => by cases hp), (fun n hn => by cases hn)⟩

/-- Reachability is closed under dependencies that stay inside `U`. -/
theorem reachIn_closed {P : Program α} {U : List α} {x a b : α}
    (ha : a ∈ reachIn P U x) (hab : depEdge P a b) (hb : b ∈ U) : b ∈ reachIn P U x := by
  obtain ⟨r, hr, hhead, hbpos⟩ := hab
  refine leastModel_is_model (reachProgram P U x) { head := b, pos := [r.head] }
    (mem_reachProgram.mpr (.inr ⟨r, hr, b, hbpos, hb, rfl⟩)) ⟨?_, fun n hn => by cases hn⟩
  intro p hp
  rcases List.mem_singleton.mp hp with rfl
  exact hhead ▸ ha

/-- Nothing outside `U` is reachable, apart from the starting atom. -/
theorem reachIn_subset {P : Program α} {U : List α} {x y : α}
    (hy : y ∈ reachIn P U x) : y = x ∨ y ∈ U := by
  obtain ⟨_, _, r', hr', hhead, _⟩ := mem_stepIter_support (reachProgram P U x) y _ hy
  rcases mem_reachProgram.mp hr' with rfl | ⟨_, _, b, _, hbU, rfl⟩
  · exact .inl hhead.symm
  · exact .inr (hhead ▸ hbU)

/-- Reachable atoms other than the start are atoms of `P`. -/
theorem reachIn_mem_atoms {P : Program α} {U : List α} {x y : α}
    (hy : y ∈ reachIn P U x) : y = x ∨ y ∈ P.atoms := by
  obtain ⟨_, _, r', hr', hhead, _⟩ := mem_stepIter_support (reachProgram P U x) y _ hy
  rcases mem_reachProgram.mp hr' with rfl | ⟨r, hrP, b, hbpos, _, rfl⟩
  · exact .inl hhead.symm
  · refine .inr (hhead ▸ ?_)
    show b ∈ P.atoms
    rw [Program.atoms, List.mem_flatMap]
    exact ⟨r, hrP, List.mem_cons.mpr (.inr (List.mem_append.mpr (.inl hbpos)))⟩

/-- Reachability is transitive. -/
theorem reachIn_trans {P : Program α} {U : List α} {x b : α}
    (hb : b ∈ reachIn P U x) : ∀ y ∈ reachIn P U b, y ∈ reachIn P U x := by
  refine leastModel_subset_model_positive ?_ (reachProgram_isPositive P U b)
  intro r' hr' hf'
  rcases mem_reachProgram.mp hr' with rfl | ⟨r, hr, c, hcpos, hcU, rfl⟩
  · exact hb
  · exact reachIn_closed (hf'.1 r.head (List.mem_singleton.mpr rfl)) ⟨r, hr, rfl, hcpos⟩ hcU

/-- If everything reachable inside `U` already lies in `L ⊆ U`, then the same
    atoms are reachable inside `L`. -/
theorem reachIn_restrict {P : Program α} {U L : List α} {b : α}
    (hLU : ∀ y ∈ L, y ∈ U) (hsub : ∀ y ∈ reachIn P U b, y ∈ L) :
    ∀ y ∈ reachIn P U b, y ∈ reachIn P L b := by
  have hmono : ∀ y ∈ reachIn P L b, y ∈ reachIn P U b := by
    refine leastModel_mono ?_ (reachProgram_isPositive P L b)
    intro r' hr'
    rcases mem_reachProgram.mp hr' with rfl | ⟨r, hr, c, hcpos, hcL, rfl⟩
    · exact mem_reachProgram.mpr (.inl rfl)
    · exact mem_reachProgram.mpr (.inr ⟨r, hr, c, hcpos, hLU c hcL, rfl⟩)
  refine leastModel_subset_model_positive ?_ (reachProgram_isPositive P U b)
  intro r' hr' hf'
  rcases mem_reachProgram.mp hr' with rfl | ⟨r, hr, c, hcpos, hcU, rfl⟩
  · exact mem_reachIn_self P L b
  · have hd : r.head ∈ reachIn P L b := hf'.1 r.head (List.mem_singleton.mpr rfl)
    have hcL : c ∈ L := hsub c (reachIn_closed (hmono _ hd) ⟨r, hr, rfl, hcpos⟩ hcU)
    exact leastModel_is_model (reachProgram P L b) { head := c, pos := [r.head] }
      (mem_reachProgram.mpr (.inr ⟨r, hr, c, hcpos, hcL, rfl⟩))
      ⟨fun p hp => by rcases List.mem_singleton.mp hp with rfl; exact hd,
        fun n hn => by cases hn⟩

/-- Set-equal sets give the same reachable atoms. -/
theorem reachIn_congr {P : Program α} {U U' : List α} {b : α}
    (h : ∀ x, x ∈ U ↔ x ∈ U') : ∀ y ∈ reachIn P U b, y ∈ reachIn P U' b := by
  refine leastModel_mono ?_ (reachProgram_isPositive P U b)
  intro r' hr'
  rcases mem_reachProgram.mp hr' with rfl | ⟨r, hr, c, hcpos, hcU, rfl⟩
  · exact mem_reachProgram.mpr (.inl rfl)
  · exact mem_reachProgram.mpr (.inr ⟨r, hr, c, hcpos, (h c).mp hcU, rfl⟩)

/-! ## Loops. -/

/-- `L` is a loop of `P`: nonempty and strongly connected in the positive
    dependency graph, with all paths inside `L`. -/
def IsLoop (P : Program α) (L : List α) : Prop :=
  L ≠ [] ∧ ∀ b ∈ L, ∀ c ∈ L, c ∈ reachIn P L b

instance (P : Program α) (L : List α) : Decidable (IsLoop P L) := by
  unfold IsLoop; exact inferInstance

theorem isLoop_congr {P : Program α} {L L' : List α}
    (h : ∀ x, x ∈ L ↔ x ∈ L') (hne : L' ≠ []) (hL : IsLoop P L) : IsLoop P L' := by
  refine ⟨hne, fun b hb c hc => ?_⟩
  exact reachIn_congr h c (hL.2 b ((h b).mpr hb) c ((h c).mpr hc))

/-! ## Picking the terminal SCC.

`absent U R` counts the atoms of `U` *missing* from `R`, so the ⊆-least
reachable set is the one with the largest `absent`. A single pass over `U`
finds it. -/

/-- Argmax of `f` over `best :: l`. -/
def argmax (f : α → Nat) : α → List α → α
  | best, [] => best
  | best, x :: xs => if f best < f x then argmax f x xs else argmax f best xs

omit [DecidableEq α] in
theorem argmax_mem (f : α → Nat) (best : α) (l : List α) :
    argmax f best l = best ∨ argmax f best l ∈ l := by
  induction l generalizing best with
  | nil => exact .inl rfl
  | cons x xs ih =>
      have hred : argmax f best (x :: xs)
          = if f best < f x then argmax f x xs else argmax f best xs := rfl
      by_cases h : f best < f x
      · rw [hred, if_pos h]
        rcases ih (best := x) with h' | h'
        · rw [h']; exact .inr (List.mem_cons_self _ _)
        · exact .inr (List.mem_cons.mpr (.inr h'))
      · rw [hred, if_neg h]
        rcases ih (best := best) with h' | h'
        · exact .inl h'
        · exact .inr (List.mem_cons.mpr (.inr h'))

omit [DecidableEq α] in
theorem argmax_ge (f : α → Nat) (best : α) (l : List α) :
    f best ≤ f (argmax f best l) ∧ ∀ x ∈ l, f x ≤ f (argmax f best l) := by
  induction l generalizing best with
  | nil => exact ⟨Nat.le_refl _, fun x hx => by cases hx⟩
  | cons x xs ih =>
      have hred : argmax f best (x :: xs)
          = if f best < f x then argmax f x xs else argmax f best xs := rfl
      by_cases h : f best < f x
      · rw [hred, if_pos h]
        obtain ⟨h₁, h₂⟩ := ih (best := x)
        refine ⟨Nat.le_trans (Nat.le_of_lt h) h₁, fun y hy => ?_⟩
        rcases List.mem_cons.mp hy with rfl | hy'
        · exact h₁
        · exact h₂ y hy'
      · rw [hred, if_neg h]
        obtain ⟨h₁, h₂⟩ := ih (best := best)
        refine ⟨h₁, fun y hy => ?_⟩
        rcases List.mem_cons.mp hy with rfl | hy'
        · exact Nat.le_trans (Nat.le_of_not_lt h) h₁
        · exact h₂ y hy'

/-- **Every nonempty set of atoms contains a loop closed inside it.**
    The loop is the terminal strongly connected component. -/
theorem exists_loop_closed (P : Program α) {U : List α} (hU : U ≠ []) :
    ∃ L : List α, (∀ x ∈ L, x ∈ U) ∧ IsLoop P L ∧
      ∀ b ∈ L, ∀ c, depEdge P b c → c ∈ U → c ∈ L := by
  match U, hU with
  | u₀ :: rest, _ =>
    let f : α → Nat := fun x => absent (u₀ :: rest) (reachIn P (u₀ :: rest) x)
    let a := argmax f u₀ rest
    have haU : a ∈ u₀ :: rest := by
      rcases argmax_mem f u₀ rest with h | h
      · exact h ▸ List.mem_cons_self _ _
      · exact List.mem_cons.mpr (.inr h)
    have hmax : ∀ x ∈ u₀ :: rest, f x ≤ f a := by
      intro x hx
      obtain ⟨h₁, h₂⟩ := argmax_ge f u₀ rest
      rcases List.mem_cons.mp hx with rfl | hx'
      · exact h₁
      · exact h₂ x hx'
    refine ⟨reachIn P (u₀ :: rest) a, ?_, ⟨?_, ?_⟩, ?_⟩
    · intro y hy
      rcases reachIn_subset hy with rfl | h
      · exact haU
      · exact h
    · intro hnil
      have := mem_reachIn_self P (u₀ :: rest) a
      rw [hnil] at this; cases this
    · -- strong connectivity
      intro b hb c hc
      have hsub : ∀ y ∈ reachIn P (u₀ :: rest) b, y ∈ reachIn P (u₀ :: rest) a :=
        reachIn_trans hb
      have hLU : ∀ y ∈ reachIn P (u₀ :: rest) a, y ∈ u₀ :: rest := by
        intro y hy
        rcases reachIn_subset hy with rfl | h
        · exact haU
        · exact h
      have hbU : b ∈ u₀ :: rest := hLU b hb
      have hback : ∀ y ∈ reachIn P (u₀ :: rest) a, y ∈ reachIn P (u₀ :: rest) b := by
        intro y hy
        by_cases hyb : y ∈ reachIn P (u₀ :: rest) b
        · exact hyb
        · exact absurd (hmax b hbU)
            (Nat.not_le_of_gt (absent_lt hsub (hLU y hy) hy hyb))
      exact reachIn_restrict hLU hsub c (hback c hc)
    · intro b hb c hbc hcU
      exact reachIn_closed hb hbc hcU

/-! ## Lin–Zhao with loop formulas for loops only. -/

/-- **The loop formulas of the loops suffice.** -/
theorem stable_of_models_of_loops {P : Program α} {I : Interp α}
    (hM : Models P I) (hL : ∀ L, IsLoop P L → (P.loopFormula L).eval I = true) :
    IsStableModel P I := by
  have hMR : Models (reduct P I) I := (models_iff_models_reduct P I).mp hM
  have hback : ∀ x ∈ leastModel (reduct P I), x ∈ I :=
    leastModel_subset_model_positive hMR (reduct_isPositive P I)
  refine (equiv_iff I (leastModel (reduct P I))).mpr ⟨fun x hxI => ?_, hback⟩
  by_cases hxM : x ∈ leastModel (reduct P I)
  · exact hxM
  · exfalso
    -- the unfounded set is nonempty
    have hUmem : ∀ y, y ∈ I.filter (fun z => decide (z ∉ leastModel (reduct P I)))
        ↔ (y ∈ I ∧ y ∉ leastModel (reduct P I)) := by
      intro y; simp [List.mem_filter]
    have hxU : x ∈ I.filter (fun z => decide (z ∉ leastModel (reduct P I))) :=
      (hUmem x).mpr ⟨hxI, hxM⟩
    have hUne : I.filter (fun z => decide (z ∉ leastModel (reduct P I))) ≠ [] := by
      intro hnil; rw [hnil] at hxU; cases hxU
    obtain ⟨L, hLU, hLoop, hLclosed⟩ := exists_loop_closed P hUne
    -- the loop formula of `L` holds, so `L` has firing external support
    obtain ⟨a, hane⟩ : ∃ a, a ∈ L := by
      match L, hLoop.1 with
      | a :: _, _ => exact ⟨a, List.mem_cons_self _ _⟩
    obtain ⟨r, hrP, hhead, hposL, hf⟩ :=
      (eval_loopFormula P I L).mp (hL L hLoop) ⟨a, hane, (hUmem a).mp (hLU a hane) |>.1⟩
    -- …but its positive body must then avoid the unfounded set entirely
    have hposM : ∀ p ∈ r.pos, p ∈ leastModel (reduct P I) := by
      intro p hp
      by_cases hpM : p ∈ leastModel (reduct P I)
      · exact hpM
      · exact absurd (hLclosed r.head hhead p ⟨r, hrP, rfl, hp⟩
          ((hUmem p).mpr ⟨hf.1 p hp, hpM⟩)) (hposL p hp)
    have hderived := leastModel_is_model (reduct P I) { r with neg := [] }
      ((mem_reduct_iff P I _).mpr ⟨r, hrP, hf.2, rfl⟩)
      ⟨hposM, fun n hn => by cases hn⟩
    exact ((hUmem r.head).mp (hLU r.head hhead)).2 hderived

/-- **Lin–Zhao.** Stability is classical modelhood plus the loop formulas of
    the loops — no longer of all `2^{|atoms|}` subsets. -/
theorem stable_iff_models_and_loops' {P : Program α} {I : Interp α} :
    IsStableModel P I ↔ Models P I ∧ ∀ L, IsLoop P L → (P.loopFormula L).eval I = true :=
  ⟨fun hS => ⟨stable_implies_models hS, fun L _ => stable_sat_loopFormula hS L⟩,
   fun ⟨hM, hL⟩ => stable_of_models_of_loops hM hL⟩

/-- The same, with the completion supplying classical modelhood. -/
theorem stable_iff_sat_completion_loops {P : Program α} {I : Interp α}
    (hI : ∀ x ∈ I, x ∈ P.atoms) :
    IsStableModel P I ↔
      Sat I P.completion ∧ ∀ L, IsLoop P L → (P.loopFormula L).eval I = true := by
  constructor
  · exact fun hS => ⟨stable_sat_completion hS, fun L _ => stable_sat_loopFormula hS L⟩
  · rintro ⟨hC, hL⟩
    exact stable_of_models_of_loops (sat_completion_supportedModel hI hC).1 hL

/-! ## The executable loop set. -/

/-- The loops of `P` over its own atoms. -/
def Program.loops (P : Program α) : List (List α) :=
  (List.allSubsets P.atoms.eraseDups).filter (IsLoop P ·)

/-- One loop formula per loop, instead of one per subset. -/
def Program.loopFormulasOfLoops (P : Program α) : List (Formula α) :=
  P.loops.map P.loopFormula

theorem stable_sat_loopFormulasOfLoops {P : Program α} {I : Interp α}
    (hS : IsStableModel P I) : Sat I P.loopFormulasOfLoops := by
  intro φ hφ
  rcases List.mem_map.mp hφ with ⟨L, _, rfl⟩
  exact stable_sat_loopFormula hS L

/-- Enumerating the loops over `atoms(P)` catches every loop that matters:
    a loop inside `I ⊆ atoms(P)` is set-equal to an enumerated one. -/
theorem stable_of_sat_loopFormulasOfLoops {P : Program α} {I : Interp α}
    (hM : Models P I) (hI : ∀ x ∈ I, x ∈ P.atoms)
    (h : Sat I P.loopFormulasOfLoops) : IsStableModel P I := by
  refine stable_of_models_of_loops hM fun L hL => ?_
  by_cases hLA : ∀ x ∈ L, x ∈ P.atoms
  · obtain ⟨L', hL'mem, hL'eq⟩ :=
      exists_mem_allSubsets P.atoms.eraseDups L
        fun x hx => mem_eraseDups.mpr (hLA x hx)
    obtain ⟨h₁, h₂⟩ := (equiv_iff L L').mp hL'eq
    have hL'ne : L' ≠ [] := by
      intro hnil
      obtain ⟨a, ha⟩ : ∃ a, a ∈ L := by
        match L, hL.1 with
        | a :: _, _ => exact ⟨a, List.mem_cons_self _ _⟩
      have := h₁ a ha
      rw [hnil] at this; cases this
    have hL' : IsLoop P L' := isLoop_congr (fun x => ⟨h₁ x, h₂ x⟩) hL'ne hL
    refine loopFormula_congr (fun x => ⟨h₂ x, h₁ x⟩) ?_
    exact h _ (List.mem_map.mpr ⟨L', List.mem_filter.mpr ⟨hL'mem, decide_eq_true hL'⟩, rfl⟩)
  · -- a loop can only leave `atoms(P)` by being a singleton `{x}` with no
    -- rule for `x`; then `x ∉ I`, and the antecedent is false
    obtain ⟨x, hxL, hxA⟩ := exists_not_of_not_forall_mem (P := fun y => y ∈ P.atoms) hLA
    have hall : ∀ y ∈ L, y = x := by
      intro y hy
      by_cases hyx : y = x
      · exact hyx
      · rcases reachIn_mem_atoms (hL.2 y hy x hxL) with h | h
        · exact absurd h.symm hyx
        · exact absurd h hxA
    refine (eval_loopFormula P I L).mpr ?_
    rintro ⟨y, hyL, hyI⟩
    rw [hall y hyL] at hyI
    exact absurd (hI x hyI) hxA

/-! ## How much smaller the translation gets. -/

#guard cycleProgram.atoms.eraseDups.length == 3
#guard cycleProgram.loopFormulas.length == 8
#guard cycleProgram.loopFormulasOfLoops.length == 4
#eval cycleProgram.loops

end LeanASP
