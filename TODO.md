# LeanASP — TODO

`lake build` is the test suite: every `#guard` and `example` must elaborate,
and no proof uses `sorry`. `./scripts/crosscheck.sh` additionally compares
the answer sets with `clingo`.

## Completed

### Core semantics (`LeanASP/Core.lean`, `LeanASP/Theorems.lean`)
- [x] `Rule`, `Program`, `Interp`, `Rule.fires`, `Models`, `step`, `stepIter`,
      `leastModel`, `reduct`, `IsStableModel` — all decidable and executable.
- [x] `Program.stableModels` with `stableModels_sound` / `_complete` / `_correct`.
- [x] Support and minimality: `mem_stepIter_support`, `stable_supported_strong`,
      `stable_minimal`, `stable_minimal_model`, `stable_antichain`.
- [x] `stable_iff_minimal_reduct` — Gelfond–Lifschitz in minimality form, the
      hinge the HT and disjunctive layers hang on.
- [x] Performance, proved sound: `step` drops heads it already has,
      `leastModelFast` exits at the fixpoint (`leastModelFast_equiv`), and
      `Program.stableModelsFast` fixes the facts and enumerates only open
      heads (`stableModelsFast_correct`).

### Completion and loop formulas
- [x] `Supported`, `SupportedModel`, `Tight`, **Fages** — `Completion.lean`.
- [x] `Formula`, `Program.completion`, `Sat`, Fages in formula form — `Formula.lean`.
- [x] **Lin–Zhao**, unfounded-set form (all subsets) — `LoopFormulas.lean`.
- [x] **Lin–Zhao over loops only** — `Dependency.lean`: positive dependency
      graph, `reachIn` as a least model, `IsLoop`, `exists_loop_closed`
      (terminal SCC by maximising `absent`), `stable_iff_models_and_loops'`,
      `stable_iff_sat_completion_loops`, and the executable `Program.loops`.
- [x] **Loops in the strict sense** — `reachIn_first_step`, `reachPos`,
      `IsLoopStrict` (paths of length ≥ 1, so a singleton is a loop only with
      a self-dependency), `isLoopStrict_of_two`,
      `stable_of_supported_of_strictLoops`,
      `stable_iff_sat_completion_strictLoops`, and the executable
      `Program.strictLoops` / `stable_of_sat_strictLoopFormulas`. For
      `cycleProgram` the formula count goes 8 subsets → 4 loops → 1.

### Equilibrium logic and language extensions
- [x] Here-and-there logic — `HT.lean`: `htEval`, `htEval_there`,
      `htEval_persist`, `htModels_toFormulas`, **`equilibrium_iff_stable`**,
      `IsEquilibriumDec`, and `equilibriumModels` with soundness and
      completeness for arbitrary formula sets.
- [x] Disjunctive programs — `Disjunctive.lean`: `IsStableModelD` as
      ⊆-minimality of the reduct, decidable minimality, enumerator with
      soundness/completeness, `dstable_supported_strong`, `dstable_antichain`,
      `dstable_iff_stable` (conservative extension), `equilibrium_iff_dstable`.
- [x] Choice rules, cardinality and weight constraints, aggregates —
      `Extensions.lean`: `atLeastW`/`atMostW` with `eval_*` and `htEval_*`
      (the monotone/antimonotone split, proved rather than stipulated),
      `cardBound`, `choiceOn`, `choiceRule`, `equilibrium_choiceOn`.
- [x] **Arbitrary aggregates**, Ferraris-style — `aggFormula` with
      `eval_aggFormula` and `htEval_aggFormula`; parity and `#count = k`
      examples, neither monotone nor antimonotone.
- [x] **Strong equivalence** — `StrongEquivalence.lean`: `HTEquiv`,
      `StronglyEquiv`, `not_stronglyEquiv_of_ht` (the separating context) and
      `stronglyEquiv_iff_htEquiv`, with `p ← q.` / `q ← p.` as the worked
      counterexample. SE-models (`stronglyEquiv_programs_iff`) and a decision
      procedure over a finite universe (`seEquivOn`,
      `stronglyEquiv_of_seEquivOn`).
- [x] **Modularity** — `Modularity.lean`: a positive program has one answer
      set (`stable_iff_equiv_leastModel_positive`), constraints only filter
      (`stable_constraints_iff`), and the **splitting theorem**
      (`splitting_theorem`, on top of `leastModel_split`).

### Propagation
- [x] **The alternating fixpoint** — `Alternating.lean`: `gamma`,
      `gamma_antitone`, `wfLower`, and the executable `wfIter` with early
      exit. `wfLowerC_subset_stable` and `stable_subset_wfUpperC` put every
      stable model inside the well-founded window, `wellFounded_sound` states
      the well-founded model, and `Program.stableModelsWF` searches only the
      window (`stableModelsWF_correct`). Stratified and positive programs are
      decided without any search.

### Front and back ends
- [x] First-order rules and a many-sorted grounder — `FirstOrder.lean`:
      `mem_ground_iff`, `allSubsts_complete`, `ground_complete`, `FORule.safe`,
      `safe_head_args`.
- [x] Certificates and the `asp_check` tactic — `Certificate.lean`:
      `checkDeriv`, `stable_of_derivation`, `certificate`, all kernel-checked.
- [x] Renaming invariance and the `Nat` interner — `Interner.lean`:
      `stable_mapAtoms`, `idx_inj`, `Program.intern`, `stable_intern`.
- [x] Surface notation, ground and first-order — `Notation.lean`:
      `"a" ⟵ ["b"] ∣ not ["c"]` and
      `atm"reach"("Y") ⟸ [atm"reach"("X"), atm"edge"("X","Y")]`, with an
      upper-case initial marking a variable.
- [x] Exhaustiveness by evaluation — `not_stable_of_not_enumerated`, with
      "`cycleProgram` has exactly one answer set" and "`p ← not p.` has none"
      as kernel-checked examples.
- [x] Export to clingo — `Clingo.lean`, plus `scripts/crosscheck.sh`, which
      compares answer sets **element by element** and currently agrees with
      clingo on every enumerated example.

### Examples
- [x] 12 propositional examples — `Examples.lean`.
- [x] Reachability and 3-colouring of a 4-cycle (18 answer sets, first-order
      and grounded) — `FirstOrder.lean`.
- [x] 4-queens, Hamiltonian path in a DAG, two-step blocks world —
      `Puzzles.lean`; solutions checked in Lean, counts confirmed by clingo.
- [x] Comparison section — `docs/comparison.md` (citations still to add).

### Benchmarks and the cross-check harness
- [x] Five ASP Competition domains in the competition's encoding/instance
      split — `Benchmarks.lean`: graph colouring, independent set,
      reachability, Hamiltonian cycle, 3-SAT, as `FOProgram` plus ground facts
      plus a per-variable domain, grounded by `Benchmark.program`.
- [x] Budget-driven harness — `scripts/crosscheck.{lean,sh}`: one code path
      for propositional and ground first-order programs (atoms printed to
      `String`), reporting `|wfOpen|` and elapsed time per program, and
      skipping anything whose window exceeds the budget instead of hanging.
      Default budget 14; the whole run is about 25 seconds.
- [x] 12 of 15 programs enumerated and identical to clingo atom for atom;
      `queens4` (window 17), `blocks` (19) and `ham-chord4` (15) are over the
      default budget and reported from clingo alone. Raising the budget does
      run them, and they still agree: at budget 15 `ham-chord4` enumerates its
      one answer set in 84 s, identical to clingo.

## Pending

### Blocking a submission
- [ ] Fill in real citations in `docs/comparison.md` §2–§3; the systems named
      there were written from memory and are unverified (no network access
      when it was written).

### Semantics still missing
- [ ] A *succinct* exhaustiveness certificate. Exhaustiveness itself is
      available by evaluation (`not_stable_of_not_enumerated`), but that means
      re-running the `2^{|open heads|}` search inside the kernel; what proof
      logging needs is a small refutation object instead.
- [ ] Uniform equivalence, and strong equivalence *relative to* a signature.
- [ ] Splitting for the disjunctive layer (`splitting_theorem` is stated for
      normal programs).
- [ ] Complexity: nothing here says answer-set existence is NP-complete
      (normal) or Σᵖ₂-complete (disjunctive).

### Performance
- [ ] The search is still subset enumeration over the well-founded window. A
      verified DPLL/CDNL-style search — unit propagation *during* search,
      unfounded-set checks, learning — is the natural next step, and is a
      project in itself. Measured: about 10⁴ candidates per second, so
      4-queens (2^17) takes 12 s and the ceiling is a window of roughly
      twenty atoms. This is the one thing standing between `Benchmarks.lean`
      and real ASP Competition instances, which ground to 10⁴–10⁷ atoms.
- [ ] Replace `List` membership with a hash- or bitset-backed `Interp` behind
      the same interface, transported along `stable_mapAtoms`.

### Benchmarks
- [ ] No parser. Competition encodings have to be transcribed into
      `FOProgram` by hand; `Clingo.lean` only prints. A reader for the
      ASP-Core-2 fragment this development covers would let the benchmark
      corpus grow without transcription.
- [ ] The fragment itself is the other limit: no arithmetic, no intervals, no
      function symbols, no aggregates in first-order rules, one head atom per
      rule. Most competition encodings use several of these on the first line.
- [ ] Disjunctive domains (strategic companies, minimal diagnosis) need the
      `Disjunctive` enumerator wired into the harness; it is a separate entry
      point from `stableModelsWF`.

### Ergonomics
- [ ] A pretty-printer for `Program`, so `#eval` output reads like ASP source
      rather than like structure literals.
