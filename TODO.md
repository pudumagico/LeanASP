# LeanASP — TODO

## Completed

- [x] Install elan + Lean 4 toolchain (`leanprover/lean4:v4.14.0`).
- [x] Scaffold Lake project (`lakefile.toml`, `lean-toolchain`, `LeanASP/`).
- [x] Implement core semantics in `LeanASP/Core.lean`:
  - `Rule`, `Program`, `Interp` types.
  - `Rule.fires` (Prop-valued, decidable), `Models`, `step`, `stepIter`,
    `Program.atoms`.
  - `leastModel` via `|atoms(P)| + 1` iterations of `step`.
  - `reduct` (Gelfond–Lifschitz).
  - `IsStableModel` plus a `Decidable` instance.
  - `Program.stableModels` — enumerator over subsets of the atom set.
- [x] 12 worked examples in `LeanASP/Examples.lean`, each with `#guard`:
  facts, Horn, NAF, NAF + exception, even loop, odd loop, constraints,
  abnormality default, reachability, 2‑colouring, pick‑one, supportedness.
- [x] Theorems in `LeanASP/Theorems.lean` (no `sorry`, stdlib only):
  - `mem_step_iff`, `step_inflationary`, `mem_step_of_fires`.
  - `stepIter_mono_le`, `stepIter_subset_atoms`.
  - `models_iff_models_reduct` — bridge between `P` and its reduct.
  - `step_subset_model_positive`, `leastModel_subset_model_positive`
    — least model is ⊆ every model of a positive program.
  - `exists_fixpoint` — `stepIter` reaches a `step`-fixpoint within
    `|atoms(P)| + 1` rounds (atom-count termination argument).
  - `stepIter_set_eq_of_fixpoint` — fixpoint stability.
  - `fixpoint_is_model`, **`leastModel_is_model`**.
  - `reduct_isPositive`.
  - **`stable_implies_models`** — every stable model is a classical model.
  - **`stable_le_models_reduct`** — every model of the reduct contains `I`
    (⊆-minimality of stable models).
  - **`stable_supported`** — every atom in a stable model is mentioned in `P`.
  - `mem_stableModels_iff`, `stableModels_sound`.
- [x] `lake build` is green and serves as the test suite.

## Pending

### Toward an ICLP submission
- [ ] Completeness of `stableModels`: every stable model with atoms in
      `P.atoms` is set-equal to some list produced by the enumerator.
- [ ] HT / equilibrium-logic layer; prove equivalence with
      `IsStableModel` for normal programs (Pearce / Ferraris).
- [ ] Translation of completion (Clark) and loop formulas (Lin–Zhao);
      soundness theorem connecting them to `IsStableModel`.
- [ ] A *certified checker* tactic `asp_check` that turns
      `IsStableModel P I` goals into kernel-checked certificates.
- [ ] Comparison section: spell out the gap to Isabelle/HOL ASP work.

### Language extensions
- [ ] Disjunctive heads: `head₁ ; head₂ ← body.`
- [ ] Choice rules: `{ a₁; …; aₙ } ← body.`
- [ ] Weight/cardinality constraints `k { … }`.
- [ ] Aggregates (sum/count) — translate to bodies à la `clingo`.
- [ ] First-order rules + a small grounder (substitute over a finite domain).

### Tooling
- [ ] Pretty notation: ``head ⟵ pos | not neg``.
- [ ] Export to `clingo` syntax for cross-checking stable-model sets.
- [ ] Performance: switch `List`/`String` to `Std.HashSet`/`Nat` interner.

### Examples backlog
- [ ] Graph 3-colouring on a 4-vertex graph.
- [ ] Hamiltonian path on a small DAG.
- [ ] N-queens for N=4.
- [ ] Diagnosis / blocks-world planning sketch.
