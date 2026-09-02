# LeanASP

A self-contained formalisation of Answer Set Programming (ASP) in Lean 4,
stdlib-only (no Mathlib dependency).

## Layout

- `LeanASP/Core.lean` — `Rule`, `Program`, `Models`, Gelfond–Lifschitz
  `reduct`, `step`, `stepIter`, `leastModel`, `IsStableModel`, and
  `Program.stableModels`. Every predicate is `Decidable`, every operator is
  executable.

- `LeanASP/Theorems.lean` — full proofs (no `sorry`) of:

  | Theorem | Meaning |
  | --- | --- |
  | `models_iff_models_reduct` | `Models P I ↔ Models (reduct P I) I` |
  | `step_inflationary`, `stepIter_mono_le` | iteration is set-monotone |
  | `stepIter_subset_atoms` | every iterated atom belongs to `P.atoms` |
  | `exists_fixpoint` | `stepIter` reaches a `step`-fixpoint within `\|atoms(P)\|+1` rounds |
  | `fixpoint_is_model`, `leastModel_is_model` | the iterate is a classical model |
  | `leastModel_subset_model_positive` | least model is the ⊆-least model of a positive program |
  | `stable_implies_models` | every stable model is a classical model |
  | `stable_le_models_reduct` | every model of the reduct contains the stable model (⊆-minimality) |
  | `stable_supported` | every atom in a stable model is mentioned in `P` (weak form) |
  | `mem_stepIter_support` | every derived atom was contributed by a rule that fired |
  | `stable_supported_strong` | genuine support: `∃ r ∈ P, r.head = x ∧ r.fires I` |
  | `models_reduct_of_models_subset` | a model of `P` inside `I` also models `reduct P I` |
  | `stable_minimal` | no proper subset of a stable model models its reduct |
  | `stable_minimal_model` | stable models are ⊆-minimal models of `P` itself |
  | `stableModels_sound` | the enumerator only returns stable models |
  | `equiv_refl`, `equiv_symm`, `equiv_trans` | `Interp.equiv` is an equivalence relation |
  | `reduct_congr` | set-equal interpretations give a syntactically equal reduct |
  | `isStableModel_congr` | stability is invariant under set-equality of `I` |
  | `exists_mem_allSubsets` | `allSubsets l` contains a set-equal copy of every sub-collection of `l` |
  | `mem_eraseDups` | `eraseDups` preserves membership (absent from Lean core) |
  | `stableModels_complete` | every stable model is enumerated, up to set-equality |
  | `stableModels_correct` | `(∃ J ∈ P.stableModels, I ≈ J) ↔ IsStableModel P I` |

- `LeanASP/Completion.lean` — Clark completion / supported-model semantics
  and Fages' theorem:

  | Theorem | Meaning |
  | --- | --- |
  | `Supported`, `SupportedModel` | completion semantics, formula-free |
  | `stable_implies_supportedModel` | every stable model is supported (no hypothesis on `P`) |
  | `Tight` | a level mapping strictly decreasing along positive bodies |
  | `stable_of_supportedModel_tight` | **Fages' theorem**: on tight programs, supported ⇒ stable |
  | `stable_iff_supportedModel_of_tight` | the two semantics coincide on tight programs |
  | `loop_supported_not_stable` | `p ← p.` — `{p}` is supported but not stable, so tightness is necessary |

- `LeanASP/Examples.lean` — 12 worked examples covering facts, Horn,
  negation as failure (with overriding), even/odd loops, constraints,
  default reasoning (`ab/1`), reachability, 2-colouring, "pick-one"
  choice, and an unsupported cycle. Each example is checked at build
  time with `#guard`, and a closing section discharges concrete
  `IsStableModel` claims with `by decide` and applies the soundness
  theorems above to the example programs.

## Build

```sh
lake build
```

Requires `elan` + Lean 4 (`leanprover/lean4:v4.14.0`).

`lake build` doubles as the test suite: every `#guard` and `example`
must elaborate, and every theorem is fully proved.

## Roadmap

See `TODO.md`. Highlights still missing for a full ICLP-style submission:
HT / equilibrium-logic equivalence, loop formulas (Lin–Zhao) to lift the
completion result off tight programs, disjunctive heads / choice /
aggregates, and a small grounder. Already proved: the enumerator is sound
and complete (`stableModels_correct`), stable models are supported
(`stable_supported_strong`) and ⊆-minimal (`stable_minimal_model`), and
the completion semantics agrees with stability on tight programs
(`stable_iff_supportedModel_of_tight`).
