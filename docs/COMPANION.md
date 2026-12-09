# Companion to LeanASP — how to read this development

This is a guide to understanding the repository, not a restatement of it. Every
source file already carries a docstring explaining *what it adds*; what follows
is the arc that connects them, the order to read them in, the handful of places
where the code does something surprising, and the mapping from the paper to
exact lines.

All line numbers refer to the files as of commit `Compile the full related-work
record into one file` (2026-09-08). If a number has drifted, `grep` the
identifier — every claim below names the identifier too.

---

## 0. What kind of document this is

Three kinds of content are interleaved in the repository, and confusing them is
the main source of difficulty:

| kind | looks like | where |
| --- | --- | --- |
| **semantics** | `def` returning `Prop` or `Bool` | `Core`, and the head of each layer |
| **decision procedures** | `instance ... : Decidable` | immediately after each `Prop` definition |
| **proofs** | `theorem`, `lemma`, long `by` blocks | `Theorems.lean` (15% of the code) and the tail of each layer |

The proofs are the bulk of the text and the least important thing to read. The
semantics is small. Twenty `def`s in `Core.lean` define all of propositional
ASP; everything else is either another layer of the same kind or a proof about
what those twenty lines do.

**Read the semantics, trust the proofs, spot-check a statement.** A proof in
this repository is not the object of study; the theorem *statement* is.

### Running it

```sh
lake build                # the test suite: every #guard and example must elaborate
./scripts/crosscheck.sh   # emits clingo syntax, compares answer sets element by element
lake env lean LeanASP/Examples.lean    # a REPL-ish environment for #eval poking
```

Because every definition computes, you can ask the code what it means instead of
reading a proof. `#eval P.stableModelsFast` on a two-rule program is faster than
any explanation.

---

## Part I — The kernel (start here)

### `LeanASP/Core.lean`, 149 lines

This file is the entire semantics. Read it top to bottom; it is short enough to
do in one sitting and everything later is a variation on it.

**Syntax (29–35).** `Rule α` is `{head, pos, neg}`. `Program α := List (Rule α)`.
`Interp α := List α` — an interpretation is a *list* of atoms, deliberately not a
`Finset`. Consequences of that choice recur everywhere: membership is `∈`,
comparison is `Interp.equiv` (39, mutual subset returning `Bool`), and two
different lists can denote the same interpretation. Every theorem that talks
about "the" answer set is therefore stated up to `equiv`, not up to `=`.

**The two predicates (45–55).** `Rule.fires r I` is `Prop`-valued and
`Decidable`; `Models P I` is `∀ r ∈ P, r.fires I → r.head ∈ I`. Note what
`Models` is *not*: it says nothing about support. A model may contain atoms no
rule produces.

**The operator (69–97).** `step P I` appends the heads of rules that fire, minus
those already present. `stepIter P n` iterates from `[]`. `leastModel P` runs
`|atoms(P)| + 1` rounds — a bound, not a loop, justified in `Theorems.lean`.
`stepUntil`/`leastModelFast` are the early-exit versions; the docstring at 90
explains why "adds nothing" is just a length check (because `step` never
re-appends an atom).

**The definition that matters (101–108).**

```lean
def reduct (P : Program α) (I : Interp α) : Program α :=
  (P.filter (fun r => decide (∀ n ∈ r.neg, n ∉ I))).map (fun r => { r with neg := [] })

def IsStableModel (P : Program α) (I : Interp α) : Prop :=
  Interp.equiv I (leastModel (reduct P I)) = true
```

Two lines. The reduct drops rules whose negative body is contradicted by `I` and
erases negative bodies; a stable model is a fixed point of "least model of the
reduct". Everything in the repository is downstream of this.

**The enumerators (112–146).** `stableModels` brute-forces all `2^|atoms|`
subsets and filters. `stableModelsFast` (146) fixes the fact atoms and chooses
only among *open* heads (heads not forced by a fact), giving `2^|open heads|`.
Both are honest definitions; that they agree is `stableModelsFast_correct`.

**Reading checkpoint.** Before moving on, be able to answer: why is `{p}` a
stable model of `p ← p.` a non-stable model? (It is a model of the reduct, but
not the *least* one.) If that is clear, the rest is bookkeeping.

---

## Part II — How every later file is organised

Each layer follows the same five-step shape. Once you recognise it you can skim
any file in a minute:

1. **Motivate in the docstring** — usually the classical result and the gap it
   fills.
2. **Define the new notion**, as `Prop`.
3. **Give it a `Decidable` instance** so it can be computed and tested.
4. **Relate it to what already exists** — the equivalence theorem, usually named
   `..._iff_...`.
5. **Pin down the boundary with a counterexample** — a small `def` plus a
   `by decide` theorem showing the implication does *not* go the other way.

Step 5 is the part worth reading closely; it is where the mathematics lives.

---

## Part III — The semantic ladder

Read in this order. Each entry gives the gap the layer closes.

### 1. `Theorems.lean` (905 lines) — the least-model machinery

No new definitions. This is where `leastModel` earns its definition:
`step_inflationary` (61), `stepIter_mono_le` (77), `stepIter_subset_atoms` (104),
`exists_fixpoint` (288), `fixpoint_is_model` (200), `leastModel_is_model` (315).

Then stability: `stable_implies_models` (341), `stable_minimal` (694) and
`stable_minimal_model` (702) — stable models are ⊆-minimal models —
`stable_supported_strong` (655), `stable_antichain` (898) — distinct stable
models are incomparable — and the hinge `stable_iff_minimal_reduct` (871), which
restates the definition as "model of the reduct that is minimal", the form the
HT and disjunctive layers need.

Read only: 61, 288, 315, 396 (`stable_supported`), 624 (`stableModels_correct`),
871, 898. Skip everything else on a first pass.

### 2. `Completion.lean` (138) — Fages

Gap: `Models` ignores support. `Supported` (29) adds it: every atom in `I` has a
rule whose body fires. `SupportedModel` (34) is model + support — semantically
the Clark completion, taken as a definition on purpose (see the file docstring:
this keeps the development formula-free and stdlib-only).

`stable_implies_supportedModel` (45) is one direction for free. The other needs
*tightness*: `Tight P lvl` (57), a level mapping decreasing along positive
bodies. `stable_of_supportedModel_tight` (69) is **Fages' theorem**.

The counterexample is `loopProgram := p ← p.` (113) with
`loop_supported_not_stable` (115): supported, not stable. That is the motivating
gap.

### 3. `Formula.lean` (225) — syntax where there was only semantics

Needed because the completion, loop formulas and HT all want actual formulas.
`Formula` (34) with `eval` (47); `Rule.bodyFormula` (103) is
`⋀pos ∧ ⋀¬neg`; `Program.completion` (152) builds `comp(P)`; `Sat` (157) is
satisfaction. The bridge: `supportedModel_sat_completion` (177),
`sat_completion_supportedModel` (184), then Fages again in syntactic form
`stable_iff_sat_completion_of_tight` (204).

### 4. `LoopFormulas.lean` (250) — Lin–Zhao, first form

Gap: Fages needs tightness; loops are exactly what tightness forbids.
`externalSupport` (62) collects rules headed in `L` whose positive body avoids
`L`; `loopFormula` (71) is `⋁L → ⋁body(ES(L))`. The theorem is
`stable_iff_models_and_loops` (185): models of the completion *that satisfy the
loop formula of every set of atoms*. `stable_iff_sat_completion_loopFormulas`
(215) is the same with `comp(P)` spelled out.

This is the **all-subsets** form — correct, but exponential and not what Lin and
Zhao actually state. That is the next layer's job.

### 5. `Dependency.lean` (590) — loops that are actually loops

The largest and most delicate file. It rebuilds the result over the positive
dependency graph: `depEdge` (44), `reachIn` (54) defined as a *least model* of a
reachability program (`reachProgram`, 48) rather than a transitive closure —
a neat trick worth understanding. `IsLoop P L` (199): `L` is closed and every
element is positively reachable from itself within `L`.

Three results, in increasing strength:
- `stable_iff_models_and_loops'` (392): loop formulas for strongly connected
  sets only.
- `exists_loop_closed` (305): every nonempty atom set contains a terminal SCC
  that is a loop — so restricting to loops loses nothing. Proved by `argmax`
  (259), maximising the set of *absent* atoms.
- `stable_iff_sat_completion_strictLoops` (466): the real Lin–Zhao, over
  `IsLoopStrict` (221).

**The trap to understand here.** There are two loop notions and the difference
is one line. `IsLoop` uses `reachIn`, which reaches a node in zero steps, so a
singleton `{p}` is a loop whenever `p` depends on itself at all. `IsLoopStrict`
(221) uses `reachPos` (212), paths of length ≥ 1, so `{p}` is a loop only with a
self-dependency. `isLoopStrict_isLoop` (227) and `isLoopStrict_of_two` (236) pin
the relationship. The payoff is visible at the end of the file: for
`cycleProgram`, the subset count goes 8 → 4 loops → 1 strict loop. If someone
asks why your Lin–Zhao statement differs from the textbook, this is the answer.

### 6. `HT.lean` (477) — Pearce, and why `imp` is primitive

An HT interpretation is a pair `(H, T)`, `H ⊆ T` — *here* (verified) and *there*
(assumed). `htEval` (43) reads atoms in `H`, and anything under a negation or the
second component of an implication in `T`. `htEval_there` (54) recovers classical
evaluation when `H = T`; `htEval_persist` (73) is the monotonicity that makes HT
work.

**The design point**: `φ → ψ` cannot be defined as `¬φ ∨ ψ` in HT, which is why
`Formula.imp` (in `Formula.lean`) is a constructor rather than defined notation.
The docstring says this explicitly — it is the kind of thing a reviewer will
test you on.

The bridge to programs is `htModels_toFormulas` (209): `(H,T) ⊨ P` iff `H` models
the reduct `P^T` and `T` models `P`. Then `IsEquilibrium` (257) and
`equilibrium_iff_stable` (263) — **Pearce's theorem**. `equilibriumModels` (401)
with `equilibriumModels_correct` (467) makes it a solver for arbitrary formula
sets, not just programs.

### 7. `StrongEquivalence.lean` (349) — Lifschitz–Pearce–Valverde

Gap: same answer sets is not enough. `p ← q.` and `q ← p.` both have answer set
`∅`, but adding `p.` separates them. `StronglyEquiv` (33) quantifies over all
contexts; `HTEquiv` (28) over all HT models.

`htEquiv_stronglyEquiv` (49) is the easy direction. The hard direction is
`not_stronglyEquiv_of_ht` (97): from a distinguishing HT model, *construct* a
context that separates the programs. That construction is `factsOf` (64) and
`clique` (77). Then `stronglyEquiv_iff_htEquiv` (160).

This theorem is the one the Agda prior art leaves open — see `docs/related-work.md`
§1.1, where `Equilibrium/StrongEquivalence.agda` proves one direction and
comments out the other. If you claim a single thing in conversation, claim this.

The file continues to `IsSEModel` (182), `stronglyEquiv_programs_iff` (189) for
normal programs, and `seEquivOn` (247) with `stronglyEquiv_of_seEquivOn` (253):
strong equivalence *decided* over a finite universe.

### 8. `Modularity.lean` (478) — splitting

Three decompositions. `stable_iff_equiv_leastModel_positive` (45): a positive
program has exactly one answer set. `stable_append_iff` (71) and
`stable_constraints_iff` (127): constraints are filters, they never add an answer
set. Then the machinery of splitting — `Splits` (148), `bottomOf` (154),
`topOf` (157), `stripU` (161), `evalTop` (176) — with `leastModel_split` (233)
as the positive core and `splitting_theorem` (374) as the Lifschitz–Turner
result, in the form: `I` is an answer set of `P` iff its `U`-part is an answer
set of the bottom and its rest is an answer set of the top evaluated against it.

### 9. `Alternating.lean` (226) — the well-founded window

`gamma` (34) is the Gelfond–Lifschitz operator `Γ I = leastModel (reduct P I)`;
stable models are its fixpoints, `stable_iff_gamma` (40). `gamma_antitone` (45)
is the key structural fact: more atoms ⇒ fewer surviving rules. Hence `Γ²` is
monotone, and iterating from `∅` gives `wfLower` (60), a lower bound on every
stable model (`wfLower_subset_stable`, 64). One more `Γ` gives `wfUpperC` (103),
an upper bound (`stable_subset_wfUpperC`, 114).

**Every stable model lies in the window `[wfLowerC, wfUpperC]`**, so
`stableModelsWF` (134) searches only there; `stableModelsWF_correct` (181). The
docstring of the closed-window cases is the interesting part: on a stratified or
positive program the window collapses and the search is trivial — 8 candidates
down to 1, 4 down to 1.

### 10. `Disjunctive.lean` (442) — a genuinely different definition

Disjunctive heads break the least-model definition: a positive disjunctive
program has several minimal models. So `IsStableModelD` (124) is defined as
*⊆-minimal* models of `dreduct` (60), via `IsMinimalModel` (119) and its
decidable version `IsMinimalModelDec` (129) — note the pattern: `Bool` version
first, `_iff` back to `Prop`, then the `Decidable` instance (152).

Everything from Part I is then re-proved in this setting
(`dStableModels_correct`, 242; `dstable_antichain`, 256), and — the theorem that
makes it safe — `dstable_iff_stable` (311): on normal programs the disjunctive
semantics agrees. Then `equilibrium_iff_dstable` (394) extends Pearce.

### 11. `Extensions.lean` (548) — choice rules, cardinality, aggregates

The surprise of the repository, and the section most likely to be asked about.
All three `clingo` features are *propositional formulas* once HT exists — no
auxiliary atoms, no translation to justify.

`atLeastW` (123) and `atMostW` (129) are the encodings. Then the two facts that
make them faithful rather than merely classically correct:

- `htEval_atLeastW` (170): a monotone bound (`#sum ≥ k`) is positive, so HT
  reads it **here**;
- `htEval_atMostW` (203): an antimonotone bound (`#sum ≤ k`) sits under a
  negation, so HT reads it **there**.

The monotone/antimonotone split is *proved* (`sumOf_le_sumTrue`, 79), not
stipulated as a definitional choice. That is the sharpest technical point in the
development.

Then `aggFormula` (294) handles an *arbitrary* aggregate via its failing sets
(`failing`, 290): `agg_world_iff` (331), `eval_aggFormula` (364),
`htEval_aggFormula` (384) — including parity and negative weights.
`equilibrium_choiceOn` (434) says a bare choice rule generates exactly the
subsets of its head.

### 12. `FirstOrder.lean` (285) — grounding

`Term`, `FOAtom`, `FORule` (26–44), then `allSubsts` (89) and `FOProgram.ground`
(94). Exactness: `mem_ground_iff` (97) and `ground_complete` (174) — no instance
is invented and none is lost. Safety: `FORule.safe` (188) and `safe_head_args`
(195). The point of the layer is that `Program GroundAtom` reuses the entire
propositional development unchanged; there is no second semantics.

### 13. `Certificate.lean` (162) — `asp_check`

`decide` proves `IsStableModel` by recomputing the least model in the kernel. A
certificate replaces that with a linear-pass witness: `checkDeriv` (29),
`derivation_sound` (37), `stable_of_derivation` (69). `certificate` (91) builds
one from a program, and `asp_check` (101) is the tactic: build, check, done.
`not_stable_of_not_enumerated` (112) is the other half — exhaustiveness by
evaluation.

### 14. `Interner.lean` (164) and the surfaces

`stable_mapAtoms` (74): stability is invariant under renaming injective on
`atoms(P)` — because the semantics only inspects atoms through equality.
`intern` (138) uses it to work over `Nat` instead of `String`, with
`stable_intern` (141). `Notation.lean` adds `"a" ⟵ ["b"] ∣ not ["c"]` (26, 52)
and `fact` (33); `Clingo.lean` prints `toClingo` (25, 36), with the constraint
idiom `bot ← body, not bot` printed back as `:- body.`

---

## Part IV — Cross-cutting patterns

**The `Prop`/`Bool` duality.** Almost every notion appears twice: as `Prop` for
proving, and as a `Bool`-valued function for computing, with an `_iff` theorem
connecting them and a `Decidable` instance bridging the two. `IsMinimalModel`
(119) / `IsMinimalModelDec` (129) / `minimalModelDec_iff` (133) is the cleanest
example; `IsStableModel` / `IsStableModelFast` is the same pattern at scale.

**Set-equality vs list-equality.** Because `Interp` is a list, order and
duplicates are meaningless but litter proofs. `equiv_iff` (Theorems 442),
`reduct_congr` (472), `isStableModel_congr` (485) are the lemmas that let you
forget it. Whenever a statement looks weaker than the textbook version, check
whether it is stated up to `equiv`.

**`by decide` as a test.** The test suite is `#guard`/`example`/`by decide` at
the bottom of most files. `chainProgram_tight` (Completion 131),
`loop_fails_loopFormula` (LoopFormulas 234), `splitEx_splits` (Modularity 461),
`oddLoop_no_answerSet` (Certificate 131). These are executable sanity checks,
not proofs of anything general.

**Two ways to validate.** Internally, the kernel checks. Externally,
`scripts/crosscheck.sh` compares against `clingo`. The second catches
transcription errors between your definitions and the language people actually
use; it proves nothing, and the paper says so.

---

## Part V — The traps

If you present this work, these are the five things likely to be probed.

1. **`{p}` is a model of `p ← p.` but not a stable model.** The definition is
   *least* model of the reduct, not any model. `loop_supported_not_stable`
   (Completion 115) is the demonstration.
2. **Loops versus strict loops.** `IsLoop` admits singletons reached in zero
   steps; `IsLoopStrict` requires a path of length ≥ 1. Different loop formula
   counts, same set of stable models. Know which statement you are quoting.
3. **`imp` is primitive in HT.** Classical equivalence `φ → ψ ≡ ¬φ ∨ ψ` fails in
   here-and-there logic. If `Formula` had defined implication, the HT layer
   would be wrong.
4. **Aggregates are evaluated in both worlds.** Monotone bound read *here*,
   antimonotone read *there*. This is a theorem about the encoding, not a
   convention.
5. **`Interp` is a list compared as a set.** Every `= true` in a statement hides
   an `Interp.equiv`; "the" answer set is only unique up to that.

---

## Part VI — Map from the paper to the code

The paper's §3 table is the index. Row → identifier → file:line.

| Layer | Identifier | Location |
| --- | --- | --- |
| Core | `stableModels_correct` | Theorems 624 |
| Core | `stable_iff_minimal_reduct` | Theorems 871 |
| Core | `stable_supported_strong` | Theorems 655 |
| Core | `stable_antichain` | Theorems 898 |
| Completion | `stable_of_supportedModel_tight` | Completion 69 |
| Completion | `stable_iff_sat_completion_of_tight` | Formula 204 |
| Loops | `stable_iff_sat_completion_loopFormulas` | LoopFormulas 215 |
| Loops | `stable_iff_models_and_loops'` | Dependency 392 |
| Loops | `exists_loop_closed` | Dependency 305 |
| Loops | `stable_iff_sat_completion_strictLoops` | Dependency 466 |
| HT | `equilibrium_iff_stable` | HT 263 |
| HT | `equilibriumModels_correct` | HT 467 |
| Equivalence | `stronglyEquiv_iff_htEquiv` | StrongEquivalence 160 |
| Equivalence | `not_stronglyEquiv_of_ht` | StrongEquivalence 97 |
| Equivalence | `stronglyEquiv_of_seEquivOn` | StrongEquivalence 253 |
| Propagation | `gamma_antitone` | Alternating 45 |
| Propagation | `stable_subset_wfUpperC` | Alternating 114 |
| Propagation | `stableModelsWF_correct` | Alternating 181 |
| Modularity | `splitting_theorem` | Modularity 374 |
| Constraints | `stable_constraints_iff` | Modularity 127 |
| Disjunctive | `dstable_iff_stable` | Disjunctive 311 |
| Grounding | `mem_ground_iff`, `ground_complete` | FirstOrder 97, 174 |
| Grounding | `safe_head_args` | FirstOrder 195 |
| Certificates | `stable_of_derivation` | Certificate 69 |
| Certificates | `not_stable_of_not_enumerated` | Certificate 112 |
| Renaming | `stable_mapAtoms` | Interner 74 |

---

## Part VII — A reading schedule

**Session 1 (2h).** `Core.lean` in full, with `#eval` on `ex1`–`ex6` from
`Examples.lean` (lines 53–120). Goal: be able to compute a stable model by hand
and check it against `stableModelsFast`.

**Session 2 (2h).** `Completion.lean` in full, then `Formula.lean` §"completion"
only. Goal: state Fages' theorem and explain in one sentence what tightness
buys. Read `loop_supported_not_stable` and be able to reproduce it.

**Session 3 (3h).** `LoopFormulas.lean` in full, then `Dependency.lean` from 199
(`IsLoop`) to 236 — skipping the proof bodies. Goal: explain why the strict loop
count for `cycleProgram` is 1 while the subset count is 8.

**Session 4 (3h).** `HT.lean` in full, then `StrongEquivalence.lean` 28–160.
Goal: explain why `φ → ψ` cannot be `¬φ ∨ ψ` here, and what the hard direction
of `stronglyEquiv_iff_htEquiv` must construct.

After that the remaining files are cheap: each is the five-step pattern applied
to a new notion, and you can skim to step 4 and step 5.

---

## Part VIII — Glossary of what you will hit

| term | meaning here |
| --- | --- |
| `Decidable p` | a proof of decidability; what makes `if`/`decide` legal |
| `decide (...) : Bool` | run the decision procedure |
| `interp` / `Interp` | interpretation = list of true atoms |
| `equiv` | mutual-subset set equality, returning `Bool` |
| `step` / `stepIter` | immediate-consequence operator and its iteration |
| `reduct` | Gelfond–Lifschitz reduct `P^I` |
| `Γ` (`gamma`) | `I ↦ leastModel (reduct P I)`; stable models are its fixpoints |
| `Supported` | every true atom has a rule whose body fires |
| `Tight` | there is a level mapping decreasing along positive bodies |
| `loop` / strict loop | closed set positively reachable from itself / with a path of length ≥ 1 |
| `external support` | rules headed in `L` whose positive body avoids `L` |
| `HT` / here-and-there | pair `(H,T)`, `H ⊆ T`; equilibrium = minimal HT models |
| `SE-model` | HT model used to decide strong equivalence |
| `wfLowerC` / `wfUpperC` | the well-founded window every stable model lies in |
| `by decide` | close a goal by evaluation; also the de facto test suite |
| `#guard` | exec-time assertion, part of `lake build` |
| `asp_check` | tactic: build a derivation certificate, then check it |
| `sorry` | an admitted goal — there are none outside a comment |

---

## Part IX — Open threads

- The paper's Conclusion is unwritten (`paper/leanasp.tex`). It is unwritten
  because the framing decision is still open.
- `FirstOrder` has a many-sorted grounder over a *supplied* domain and no
  function symbols. That is the natural next layer.
- `Certificate` checks a witness but is not yet a proof-logging format that a
  third party could consume independently of Lean.
- `docs/comparison.md` states in its own text that its claims about other
  systems are from memory and need re-checking before any submission. Do not
  copy from that file into a paper.
- The prior-art search in `docs/related-work.md` §9 leaves LNCS venue TOCs
  unchecked (LPNMR, JELIA, ICLP, ASPOCP, NMR, CILC, KR). Until that is closed,
  every "first published" sentence in the paper is hedged.
