# LeanASP

A self-contained formalisation of Answer Set Programming in Lean 4,
stdlib-only (no Mathlib), no `sorry`. Every definition is executable and
every semantics in the chain

    reduct  →  completion  →  loop formulas  →  here-and-there  →  extensions

is proved to agree with the others.

```sh
lake build                     # builds and runs the whole test suite (#guard/example)
./scripts/crosscheck.sh        # compares the answer sets with clingo (~25s)
./scripts/crosscheck.sh /tmp 17  # …with a larger search budget
```

Requires `elan` + Lean 4 (`leanprover/lean4:v4.14.0`). `clingo` is optional
and only used by the cross-check.

## Layers

| Module | What it adds |
| --- | --- |
| `Core` | `Rule`, `Program`, `Models`, reduct, `step`/`stepIter`, `leastModel`, `IsStableModel`, enumerators |
| `Theorems` | soundness, completeness, support, minimality, the fast enumerator |
| `Completion` | supported models, tightness, Fages' theorem |
| `Formula` | propositional syntax, the Clark completion as formulas |
| `LoopFormulas` | Lin–Zhao in unfounded-set form |
| `Dependency` | positive dependency graph, loops, Lin–Zhao over loops only |
| `HT` | here-and-there logic, equilibrium models, a solver for any formula set |
| `StrongEquivalence` | strong equivalence = HT equivalence |
| `Modularity` | positive programs, constraints, the splitting theorem |
| `Alternating` | the alternating fixpoint, well-founded approximation, pruned search |
| `Disjunctive` | disjunctive heads, minimal-model semantics |
| `Extensions` | choice rules, cardinality and weight bounds, aggregates |
| `FirstOrder` | variables, a many-sorted grounder, safety |
| `Certificate` | derivation certificates and the `asp_check` tactic |
| `Interner` | renaming invariance, atoms interned as `Nat` |
| `Notation` | `"a" ⟵ ["b"] ∣ not ["c"]` surface syntax |
| `Clingo` | export to clingo syntax |
| `Examples`, `Puzzles` | 12 worked examples; 4-queens, Hamiltonian path, blocks world |
| `Benchmarks` | competition-style encodings (colouring, independent set, reachability, Hamiltonian cycle, 3-SAT) on miniature instances |

## Headline theorems

### Stable models (`Core`, `Theorems`)

| Theorem | Meaning |
| --- | --- |
| `stableModels_correct` | the enumerator returns exactly the stable models, up to set-equality |
| `stableModelsFast_correct` | the same, fixing facts and choosing only among open heads |
| `leastModelFast_equiv` | the early-exit least model equals the specification |
| `stable_implies_models` | every stable model is a classical model |
| `stable_supported_strong` | every atom has a rule that fires for it: `∃ r ∈ P, r.head = x ∧ r.fires I` |
| `stable_minimal_model` | stable models are ⊆-minimal models of `P` |
| `stable_antichain` | distinct stable models are ⊆-incomparable |
| `stable_iff_minimal_reduct` | Gelfond–Lifschitz in minimality form |

### Completion and loop formulas (`Completion`, `Formula`, `LoopFormulas`, `Dependency`)

| Theorem | Meaning |
| --- | --- |
| `stable_of_supportedModel_tight` | **Fages**: on tight programs, supported ⇒ stable |
| `stable_iff_sat_completion_of_tight` | the same, in terms of `comp(P)` |
| `stable_iff_sat_completion_loopFormulas` | **Lin–Zhao**, unfounded-set form (all subsets) |
| `exists_loop_closed` | every nonempty atom set contains a terminal SCC that is a loop |
| `stable_iff_models_and_loops'` | Lin–Zhao with loop formulas for strongly connected sets only |
| `stable_iff_sat_completion_strictLoops` | **Lin–Zhao proper**: `comp(P)` plus the loop formulas of the genuine loops (paths of length ≥ 1) |
| `stable_of_sat_strictLoopFormulas` | the executable form, over `Program.strictLoops` |
| `loop_supported_not_stable`, `loop_fails_loopFormula` | `p ← p.` — why tightness and loop formulas are needed |

### Equilibrium logic and extensions (`HT`, `Disjunctive`, `Extensions`)

| Theorem | Meaning |
| --- | --- |
| `htModels_toFormulas` | `(H,T) ⊨ P` iff `H` models the reduct `P^T` and `T` models `P` |
| `equilibrium_iff_stable` | **Pearce**: equilibrium models = stable models |
| `equilibriumModels_correct` | an executable solver for arbitrary formula sets |
| `dstable_iff_stable` | disjunctive semantics is a conservative extension |
| `equilibrium_iff_dstable` | Pearce for disjunctive programs |
| `dstable_supported_strong` | disjunctive support: a firing rule whose other heads are false |
| `htEval_atLeastW` / `htEval_atMostW` | lower bounds are read *here*, upper bounds *there* — the monotone/antimonotone split, as a theorem about the encoding |
| `equilibrium_choiceOn` | a bare choice rule generates exactly the subsets of its head |
| `eval_aggFormula`, `htEval_aggFormula` | Ferraris' encoding of an *arbitrary* aggregate (parity, `#count = k`, negative weights): in HT it is evaluated in both worlds |
| `stronglyEquiv_iff_htEquiv` | **strong equivalence is HT equivalence** (Lifschitz–Pearce–Valverde) |
| `not_stronglyEquiv_of_ht` | the separating context, built from a distinguishing HT model |
| `stronglyEquiv_programs_iff` | for normal programs: equality of SE-models |
| `stronglyEquiv_of_seEquivOn` | `seEquivOn P Q A` **decides** strong equivalence over a universe `A` |

### Propagation (`Alternating`)

| Theorem | Meaning |
| --- | --- |
| `gamma_antitone` | `Γ P I = leastModel (reduct P I)` is antitone |
| `wfLower_subset_stable`, `stable_subset_wfUpperC` | **every stable model sits inside the well-founded window** |
| `wellFounded_sound` | the well-founded model: atoms forced true, heads ruled out |
| `stableModelsWF_correct` | searching only the window finds exactly the answer sets |

On a stratified or positive program the window closes and no search happens
at all: `reachGround` goes from 8 candidates to 1, and `p ← not q. r ← p.`
from 4 to 1. On a genuine choice the window stays open, as it must.

### Modularity (`Modularity`)

| Theorem | Meaning |
| --- | --- |
| `stable_iff_equiv_leastModel_positive` | a positive program has exactly one answer set |
| `stable_constraints_iff` | constraints only filter: they remove answer sets, never add one |
| `splitting_theorem` | **Lifschitz–Turner**: answer sets of `P` = answer sets of the bottom, extended by answer sets of the partially evaluated top |
| `leastModel_split` | the positive core of it: the least model splits along `U` |

### Grounding, certificates, renaming (`FirstOrder`, `Certificate`, `Interner`)

| Theorem | Meaning |
| --- | --- |
| `mem_ground_iff`, `ground_complete` | the grounder produces exactly the intended instances |
| `safe_head_args` | in a firing instance of a safe rule, every head argument is a constant of the rule or occurs in `I` |
| `stable_of_derivation` | a passing derivation certificate plus modelhood is stability |
| `not_stable_of_not_enumerated` | exhaustiveness by evaluation: what the enumerator omits is not an answer set |
| `stable_mapAtoms` | stability is invariant under renaming injective on `atoms(P)` |

## Using it

```lean
import LeanASP
open LeanASP

def P : Program String :=
  [ "p" ⟵ [] ∣ not ["q"]
  , "q" ⟵ [] ∣ not ["p"] ]

#eval P.stableModelsFast          -- [["q"], ["p"]]

example : IsStableModel P ["p"] := by asp_check

#eval IO.println P.toClingo       -- p :- not q.
                                  -- q :- not p.
```

First-order programs are written with `FOAtom`/`FORule`, or in surface
syntax, and ground with `FOProgram.ground`, which takes a domain *per
variable* so that programs can be many-sorted:

```lean
def reach : FOProgram :=
  [ atm"edge"("a", "b") ⟸ []
  , atm"reach"("a") ⟸ []
  , atm"reach"("Y") ⟸ [atm"reach"("X"), atm"edge"("X", "Y")] ]
```

An argument starting with an upper-case letter is a variable. See
`colourProgram` in `FirstOrder.lean`: 3-colouring a 4-cycle, 18 answer sets,
matching clingo atom for atom.

## Cross-checking against clingo

`scripts/crosscheck.sh [dir] [budget]` exports every program of the suite and
compares the answer sets with `clingo` **element by element**, not just by
count. `window` is `|wfOpen|`, the atoms the well-founded approximation leaves
undecided; the search costs `2^window` candidates, so a program whose window
exceeds `budget` (default 14) is handed to `clingo` alone rather than hanging
the run.

```
choice       window=2   lean=2    clingo=2         0ms  answer sets identical
cycle        window=0   lean=1    clingo=1         1ms  answer sets identical
loop         window=0   lean=1    clingo=1         0ms  answer sets identical
constraint   window=3   lean=1    clingo=1         0ms  answer sets identical
split        window=4   lean=2    clingo=2         1ms  answer sets identical
queens4      window=17  lean=(over budget 14) clingo=2
hamiltonian  window=14  lean=1    clingo=1      4308ms  answer sets identical
blocks       window=19  lean=(over budget 14) clingo=23
colour-c4    window=13  lean=18   clingo=18     4756ms  answer sets identical
colour-p4    window=13  lean=24   clingo=24     4514ms  answer sets identical
indset-c4    window=9   lean=7    clingo=7       162ms  answer sets identical
reach-p4     window=0   lean=1    clingo=1         8ms  answer sets identical
ham-tri      window=12  lean=1    clingo=1      4396ms  answer sets identical
ham-chord4   window=15  lean=(over budget 14) clingo=1
sat3         window=10  lean=4    clingo=4       472ms  answer sets identical
```

Programs over budget are still checked in Lean on specific interpretations
(`IsStableModelFast` on one candidate is cheap); only the enumeration is left
to `clingo`.

## Benchmarks

`LeanASP/Benchmarks.lean` carries five ASP Competition domains in the
competition's own encoding/instance split: a `FOProgram` with variables, a set
of ground facts, and the domain each variable ranges over. `Benchmark.program`
grounds the pair.

| Domain | What it exercises | Window |
| --- | --- | --- |
| `colour` | choice by mutual negation, a constraint over an edge relation | 3·nodes + 1 |
| `indset` | in/out choice, a binary constraint | 2·nodes + 1 |
| `reach` | negation-free, so the well-founded model decides everything | 0 |
| `ham` | reachability recursing through a choice: **not tight**, so loop formulas are what justify it | 2·edges + nodes + 1 |
| `sat` | guess-and-check, derived `sat/1`, a constraint under negation | 2·vars + clauses + 1 |

The instances are tiny on purpose. `stableModelsWF` searches `2^window`
candidates at roughly 10⁴ per second, so the ceiling is around twenty
undecided atoms, while a real competition instance grounds to 10⁴–10⁷ atoms.
These benchmarks test the **semantics** against `clingo` on real encodings;
they do not test the search on real instances, and cannot until the enumerator
is replaced by a verified CDNL search.

Everything here stays inside the fragment the development covers: no
arithmetic, no intervals, no function symbols, no aggregates, one head atom
per rule. Inequality is supplied as `neq/2` facts, since the fragment has no
built-in comparison.

## Roadmap

See `TODO.md` for what is done and what is left, and `docs/comparison.md`
for how this relates to verified solving, proof logging, and program
verification — including the gaps that are still open.

Every headline theorem depends only on `propext` and `Quot.sound`; not even
`Classical.choice` is used (`#print axioms`).
