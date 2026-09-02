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
- [x] Completeness of `stableModels` (`LeanASP/Theorems.lean`):
  - `equiv_iff` plus `equiv_refl`/`equiv_symm`/`equiv_trans` — `Interp.equiv`
    is an equivalence relation on interpretations.
  - `reduct_congr`, `isStableModel_congr` — stability is invariant under
    set-equality of `I`.
  - `exists_mem_allSubsets` — `List.allSubsets l` contains a set-equal copy
    of every sub-collection of `l`.
  - `mem_eraseDups` — membership lemma for `List.eraseDups` (Lean core
    defines the function but proves no such lemma).
  - **`stableModels_complete`**, **`stableModels_correct`** — the enumerator
    returns exactly the stable models, up to set-equality.
- [x] Supportedness and minimality (`LeanASP/Theorems.lean`):
  - `mem_stepIter_support` — every atom derived by round `n` was contributed
    by a rule that fired at some strictly earlier round.
  - **`stable_supported_strong`** — `∀ x ∈ I, ∃ r ∈ P, r.head = x ∧ r.fires I`.
    The genuine support witness; `stable_supported` keeps the weak `x ∈ P.atoms`
    form, and its section comment no longer overstates it.
  - `models_reduct_of_models_subset` — a model of `P` contained in `I` also
    models `reduct P I`.
  - `stable_minimal` — rewritten to conclude `Interp.equiv I J`; the previously
    unused `_hSub` hypothesis is now load-bearing.
  - **`stable_minimal_model`** — stable models are ⊆-minimal models of `P`.
- [x] Clark completion layer in `LeanASP/Completion.lean`:
  - `Supported` / `SupportedModel` — completion semantics for normal programs,
    stated without a formula syntax. Both `Decidable`.
  - `stable_implies_supportedModel` — holds for every program.
  - `Tight` — level mapping strictly decreasing along positive bodies.
  - **`stable_of_supportedModel_tight`** — Fages' theorem, by induction on the
    atom's level; `leastModel_is_model` closes each derivation step.
  - `stable_iff_supportedModel_of_tight`.
  - `loop_supported_not_stable` — `p ← p.` shows tightness cannot be dropped.
  - `chainProgram` example derives stability *through* Fages rather than by
    `decide` on `IsStableModel`.
- [x] Propositional syntax for the completion (`LeanASP/Formula.lean`):
  - `Formula` (atom/⊥/¬/∧/∨/↔) with `eval`, `conjAll`, `disjAll` and their
    membership lemmas; `Rule.bodyFormula`, `Program.rulesFor`.
  - `Program.completion` — the real Clark completion as a list of formulas,
    one `a ↔ ⋁_{head(r)=a} body(r)` per atom of `P`.
  - `Sat I Γ` (decidable) and `sat_completion_iff_atoms`.
  - **`supportedModel_sat_completion`** (no side condition) and
    **`sat_completion_supportedModel`** (needs `I ⊆ atoms(P)`, since `comp(P)`
    constrains only the atoms `P` mentions); `sat_completion_iff`.
  - **`stable_sat_completion`**, **`stable_iff_sat_completion_of_tight`** —
    Fages' theorem in syntactic form.
  - `loop_sat_completion_not_stable` — `p ↔ p` holds of `{p}`, which is the
    exact gap loop formulas close.
- [x] Loop formulas (`LeanASP/LoopFormulas.lean`), unfounded-set form:
  - `Formula.imp` + `eval_imp`; `eval_disjAll_atoms`, `eval_disjAll_bodies_of`.
  - `Program.externalSupport`, `Program.loopFormula`, `eval_loopFormula`,
    `loopFormula_congr` (set-equal `L` give the same truth value).
  - `exists_extSupport_of_stepIter` — the rule that first reaches `L` in the
    reduct's derivation has its positive body outside `L`.
  - **`stable_sat_loopFormula`** — a stable model satisfies the loop formula
    of *every* set of atoms, tightness or not.
  - **`stable_of_models_of_loopFormula`** — the converse needs exactly one
    loop formula: that of the unfounded set `I \ leastModel(Pᴵ)`.
  - **`stable_iff_models_and_loops`**, **`stable_iff_sat_completion_loopFormulas`**
    — Lin–Zhao: over `atoms(P)`, models of `comp(P) ∪ LF(P)` = stable models.
  - `loop_fails_loopFormula`; `cycleProgram` derives stability of a *non-tight*
    program through the theorem.
- [x] `lake build` is green and serves as the test suite.

## Pending

### Toward an ICLP submission
- [ ] HT / equilibrium-logic layer; prove equivalence with
      `IsStableModel` for normal programs (Pearce / Ferraris).
- [ ] Restrict the loop formulas to genuine loops (SCCs of the positive
      dependency graph) instead of all subsets, cutting `2^{|atoms|}` down to
      the loops of `P`. Needs reachability + a terminal-SCC argument.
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
