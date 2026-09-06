import LeanASP.HT

/-!
# Strong equivalence

Two programs are *strongly equivalent* when they can be swapped for one
another inside any larger program without changing the answer sets. Ordinary
equivalence — same answer sets — is not enough: `p ← q.` and `q ← p.` have
the same answer sets (only `∅`), but adding `p.` separates them.

Lifschitz, Pearce and Valverde identified the right criterion: strong
equivalence *is* equivalence in the logic of here-and-there. That is the
theorem this file proves, in both directions.

* `HTEquiv` — the same HT models, for every `H ⊆ T`.
* `StronglyEquiv` — interchangeable in every context.
* `htEquiv_stronglyEquiv` — the easy direction.
* `not_stronglyEquiv_of_ht` — the construction: from a distinguishing HT
  model, a context that separates the two programs.
* `stronglyEquiv_iff_htEquiv` — **strong equivalence = HT equivalence**.
-/

namespace LeanASP

variable {α : Type} [DecidableEq α]

/-- `Γ` and `Δ` have the same here-and-there models. -/
def HTEquiv (Γ Δ : List (Formula α)) : Prop :=
  ∀ H T : Interp α, (∀ x ∈ H, x ∈ T) → (HTModels H T Γ ↔ HTModels H T Δ)

/-- `Γ` and `Δ` may be exchanged inside any context without changing the
    equilibrium models. -/
def StronglyEquiv (Γ Δ : List (Formula α)) : Prop :=
  ∀ (Ctx : List (Formula α)) (T : Interp α),
    IsEquilibrium (Γ ++ Ctx) T ↔ IsEquilibrium (Δ ++ Ctx) T

/-! ## The easy direction. -/

theorem htEquiv_equilibrium {Γ Δ : List (Formula α)} (h : HTEquiv Γ Δ)
    (Ctx : List (Formula α)) (T : Interp α) (hE : IsEquilibrium (Γ ++ Ctx) T) :
    IsEquilibrium (Δ ++ Ctx) T := by
  obtain ⟨hTot, hMin⟩ := hE
  obtain ⟨hΓ, hCtx⟩ := (htModels_append T T Γ Ctx).mp hTot
  refine ⟨(htModels_append T T Δ Ctx).mpr ⟨(h T T (fun _ hx => hx)).mp hΓ, hCtx⟩, ?_⟩
  intro H hHT hH
  obtain ⟨hHΔ, hHCtx⟩ := (htModels_append H T Δ Ctx).mp hH
  exact hMin H hHT ((htModels_append H T Γ Ctx).mpr ⟨(h H T hHT).mpr hHΔ, hHCtx⟩)

theorem htEquiv_stronglyEquiv {Γ Δ : List (Formula α)} (h : HTEquiv Γ Δ) :
    StronglyEquiv Γ Δ :=
  fun Ctx T => ⟨htEquiv_equilibrium h Ctx T,
    htEquiv_equilibrium (fun H T hHT => (h H T hHT).symm) Ctx T⟩

/-! ## The construction.

Given an HT model that tells `Γ` and `Δ` apart, we build a context in which
one has `T` as an equilibrium model and the other does not. Two contexts are
needed. When `T` is not even a classical model of `Δ`, the facts of `T` are
enough. Otherwise the context asserts the atoms of `H` and makes all atoms of
`T \ H` interderivable, which leaves exactly two candidate here-worlds, `H`
and `T`. -/

/-- The context asserting every atom of `X`. -/
def factsOf (X : Interp α) : List (Formula α) := X.map Formula.atom

theorem htModels_factsOf (H T X : Interp α) :
    HTModels H T (factsOf X) ↔ ∀ x ∈ X, x ∈ H := by
  constructor
  · intro h x hx
    have := h (Formula.atom x) (List.mem_map.mpr ⟨x, hx, rfl⟩)
    exact of_decide_eq_true this
  · rintro h φ hφ
    rcases List.mem_map.mp hφ with ⟨x, hx, rfl⟩
    exact decide_eq_true (h x hx)

/-- The context making every atom of `D` derivable from every other. -/
def clique (D : Interp α) : List (Formula α) :=
  D.flatMap fun c => D.map fun b => Formula.imp (Formula.atom c) (Formula.atom b)

theorem htModels_clique (H T D : Interp α) (hD : ∀ x ∈ D, x ∈ T) :
    HTModels H T (clique D) ↔ ∀ c ∈ D, c ∈ H → ∀ b ∈ D, b ∈ H := by
  constructor
  · intro h c hc hcH b hb
    have hmem : Formula.imp (Formula.atom c) (Formula.atom b) ∈ clique D :=
      List.mem_flatMap.mpr ⟨c, hc, List.mem_map.mpr ⟨b, hb, rfl⟩⟩
    have := (htEval_imp H T _ _).mp (h _ hmem)
    exact of_decide_eq_true (this.1 (decide_eq_true hcH))
  · intro h φ hφ
    rcases List.mem_flatMap.mp hφ with ⟨c, hc, hmem⟩
    rcases List.mem_map.mp hmem with ⟨b, hb, rfl⟩
    refine (htEval_imp H T _ _).mpr ⟨fun hcH => ?_, fun _ => ?_⟩
    · exact decide_eq_true (h c hc (of_decide_eq_true hcH) b hb)
    · exact decide_eq_true (hD b hb)

/-- **The separating context.** If `(H, T)` is an HT model of `Γ` but not of
    `Δ`, then `Γ` and `Δ` are not strongly equivalent. -/
theorem not_stronglyEquiv_of_ht {Γ Δ : List (Formula α)} {H T : Interp α}
    (hHT : ∀ x ∈ H, x ∈ T) (hΓ : HTModels H T Γ) (hΔ : ¬ HTModels H T Δ) :
    ¬ StronglyEquiv Γ Δ := by
  intro hSE
  by_cases hTΔ : HTModels T T Δ
  · -- `T` is a classical model of `Δ`, so `H` must be a proper subset of `T`
    have hne : ¬ ∀ x ∈ T, x ∈ H := by
      intro hTH
      exact hΔ (htModels_congr (fun x => ⟨fun hx => hTH x hx, fun hx => hHT x hx⟩) hTΔ)
    -- the context: the atoms of `H`, plus a clique on `T \ H`
    have hDT : ∀ x ∈ T.filter (fun y => decide (y ∉ H)), x ∈ T :=
      fun x hx => (List.mem_filter.mp hx).1
    have hDmem : ∀ x, x ∈ T.filter (fun y => decide (y ∉ H)) ↔ (x ∈ T ∧ x ∉ H) := by
      intro x; simp [List.mem_filter]
    let Ctx := factsOf H ++ clique (T.filter (fun y => decide (y ∉ H)))
    -- what the context says about a here-world below `T`
    have hCtxH : HTModels H T Ctx := by
      refine (htModels_append H T _ _).mpr ⟨(htModels_factsOf H T H).mpr fun _ hx => hx, ?_⟩
      refine (htModels_clique H T _ hDT).mpr fun c hc hcH b _ => ?_
      exact absurd hcH ((hDmem c).mp hc).2
    have hCtxT : HTModels T T Ctx := by
      refine (htModels_append T T _ _).mpr ⟨(htModels_factsOf T T H).mpr hHT, ?_⟩
      exact (htModels_clique T T _ hDT).mpr fun _ _ _ b hb => hDT b hb
    have hsplit : ∀ H' : Interp α, (∀ x ∈ H', x ∈ T) → HTModels H' T Ctx →
        (∀ x ∈ T, x ∈ H') ∨ (∀ x ∈ H', x ∈ H) := by
      intro H' hH'T hH'
      obtain ⟨hfacts, hcl⟩ := (htModels_append H' T _ _).mp hH'
      have hHH' : ∀ x ∈ H, x ∈ H' := (htModels_factsOf H' T H).mp hfacts
      by_cases hcase : ∃ c ∈ T.filter (fun y => decide (y ∉ H)), c ∈ H'
      · obtain ⟨c, hc, hcH'⟩ := hcase
        refine .inl fun x hx => ?_
        by_cases hxH : x ∈ H
        · exact hHH' x hxH
        · exact (htModels_clique H' T _ hDT).mp hcl c hc hcH' x ((hDmem x).mpr ⟨hx, hxH⟩)
      · refine .inr fun x hx => ?_
        by_cases hxH : x ∈ H
        · exact hxH
        · exact absurd ⟨x, (hDmem x).mpr ⟨hH'T x hx, hxH⟩, hx⟩ hcase
    -- `T` is in equilibrium for `Δ ++ Ctx`
    have hEΔ : IsEquilibrium (Δ ++ Ctx) T := by
      refine ⟨(htModels_append T T _ _).mpr ⟨hTΔ, hCtxT⟩, fun H' hH'T hH' => ?_⟩
      obtain ⟨hH'Δ, hH'Ctx⟩ := (htModels_append H' T _ _).mp hH'
      rcases hsplit H' hH'T hH'Ctx with h | h
      · exact h
      · have hHH' : ∀ x ∈ H, x ∈ H' :=
          (htModels_factsOf H' T H).mp ((htModels_append H' T _ _).mp hH'Ctx).1
        exact absurd (htModels_congr (fun x => ⟨fun hx => h x hx, fun hx => hHH' x hx⟩) hH'Δ) hΔ
    -- …but not for `Γ ++ Ctx`, because `H` is a strictly smaller HT model
    have hEΓ : ¬ IsEquilibrium (Γ ++ Ctx) T := by
      rintro ⟨_, hMin⟩
      exact hne (hMin H hHT ((htModels_append H T _ _).mpr ⟨hΓ, hCtxH⟩))
    exact hEΓ ((hSE Ctx T).mpr hEΔ)
  · -- `T` is not even a classical model of `Δ`: the facts of `T` suffice
    have hEΓ : IsEquilibrium (Γ ++ factsOf T) T := by
      refine ⟨(htModels_append T T _ _).mpr
        ⟨htModels_total hHT hΓ, (htModels_factsOf T T T).mpr fun _ hx => hx⟩, ?_⟩
      intro H' _ hH'
      exact (htModels_factsOf H' T T).mp ((htModels_append H' T _ _).mp hH').2
    have hEΔ := (hSE (factsOf T) T).mp hEΓ
    exact hTΔ ((htModels_append T T _ _).mp hEΔ.1).1

/-! ## The theorem. -/

theorem stronglyEquiv_iff_htEquiv (Γ Δ : List (Formula α)) :
    StronglyEquiv Γ Δ ↔ HTEquiv Γ Δ := by
  refine ⟨fun hSE H T hHT => ?_, htEquiv_stronglyEquiv⟩
  constructor
  · intro hΓ
    by_cases hΔ : HTModels H T Δ
    · exact hΔ
    · exact absurd hSE (not_stronglyEquiv_of_ht hHT hΓ hΔ)
  · intro hΔ
    by_cases hΓ : HTModels H T Γ
    · exact hΓ
    · exact absurd (fun Ctx T => (hSE Ctx T).symm)
        (not_stronglyEquiv_of_ht hHT hΔ hΓ)

/-! ## Examples.

`p ← q.` and `q ← p.` have the same answer sets — only `∅` — and are the
standard example of programs that must not be interchanged: adding the fact
`q.` gives `{p, q}` on one side and `{q}` on the other. The HT model
`({}, {p})` is what detects this. -/

def pFromQ : List (Formula String) := [Formula.imp (Formula.atom "q") (Formula.atom "p")]
def qFromP : List (Formula String) := [Formula.imp (Formula.atom "p") (Formula.atom "q")]

-- ordinary equivalence: both have `∅` as their only equilibrium model
#guard (equilibriumModels pFromQ).length == 1
#guard (equilibriumModels qFromP).length == 1
#guard (equilibriumModels (pFromQ ++ factsOf ["q"])).length == 1
#guard (equilibriumModels (qFromP ++ factsOf ["q"])).length == 1
#eval equilibriumModels (pFromQ ++ factsOf ["q"])
#eval equilibriumModels (qFromP ++ factsOf ["q"])

/-- …but they are not strongly equivalent, and `({}, {p})` is the witness. -/
example : ¬ StronglyEquiv pFromQ qFromP :=
  not_stronglyEquiv_of_ht (H := []) (T := ["p"]) (by decide) (by decide) (by decide)

/-- Adding a tautology is always safe. -/
example (p : String) :
    StronglyEquiv [Formula.atom p]
      [Formula.atom p, Formula.imp (Formula.atom p) (Formula.atom p)] := by
  refine htEquiv_stronglyEquiv fun H T _ => ⟨fun h φ hφ => ?_, fun h φ hφ => ?_⟩
  · rcases List.mem_cons.mp hφ with rfl | hφ'
    · exact h _ (List.mem_cons_self _ _)
    · rcases List.mem_singleton.mp hφ' with rfl
      exact (htEval_imp H T _ _).mpr ⟨id, id⟩
  · exact h φ (List.mem_cons.mpr (.inl (List.mem_singleton.mp hφ)))

end LeanASP
