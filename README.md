# LeanASP

A self-contained formalisation of Answer Set Programming in Lean 4,
stdlib-only (no Mathlib), no `sorry`. Every definition is executable and
every semantics in the chain

    reduct  →  completion  →  loop formulas  →  here-and-there  →  extensions

is proved to agree with the others.

```sh
lake build              # builds and runs the whole test suite (#guard/example)
./scripts/crosscheck.sh # compares the answer sets with clingo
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
| `Disjunctive` | disjunctive heads, minimal-model semantics |
| `Extensions` | choice rules, cardinality and weight bounds, aggregates |
| `FirstOrder` | variables, a many-sorted grounder, safety |
| `Certificate` | derivation certificates and the `asp_check` tactic |
| `Interner` | renaming invariance, atoms interned as `Nat` |
| `Notation` | `"a" ⟵ ["b"] ∣ not ["c"]` surface syntax |
| `Clingo` | export to clingo syntax |
| `Examples`, `Puzzles` | 12 worked examples; 4-queens, Hamiltonian path, blocks world |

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
| `stable_iff_models_and_loops'` | **Lin–Zhao proper**: only the loop formulas of loops are needed |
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

### Grounding, certificates, renaming (`FirstOrder`, `Certificate`, `Interner`)

| Theorem | Meaning |
| --- | --- |
| `mem_ground_iff`, `ground_complete` | the grounder produces exactly the intended instances |
| `safe_head_args` | in a firing instance of a safe rule, every head argument is a constant of the rule or occurs in `I` |
| `stable_of_derivation` | a passing derivation certificate plus modelhood is stability |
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

First-order programs are written with `FOAtom`/`FORule` and ground with
`FOProgram.ground`, which takes a domain *per variable* so that programs can
be many-sorted (see `colourProgram` in `FirstOrder.lean`: 3-colouring a
4-cycle, 18 answer sets, confirmed by clingo).

## Cross-checking against clingo

`scripts/crosscheck.sh` exports every example, counts answer sets with
`clingo`, and compares:

```
choice       lean=2 clingo=2  ok
cycle        lean=1 clingo=1  ok
loop         lean=1 clingo=1  ok
constraint   lean=1 clingo=1  ok
queens4      lean=(not enumerated) clingo=2
hamiltonian  lean=(not enumerated) clingo=1
blocks       lean=(not enumerated) clingo=23
reach        lean=1 clingo=1  ok
colour       lean=18 clingo=18  ok
```

Programs marked "not enumerated" are checked in Lean on specific
interpretations instead; the subset enumeration is `2^{|open heads|}`.

## Roadmap

See `TODO.md` for what is done and what is left, and `docs/comparison.md`
for how this relates to verified solving, proof logging, and program
verification — including the gaps that are still open.
