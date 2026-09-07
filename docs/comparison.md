# Where LeanASP sits, and what is still missing

This is the comparison section for a paper submission. It states what
LeanASP proves, how that differs in kind from the mechanised-verification
work around ASP, and what would have to be added before the comparison can
be made against a specific system.

**Citations are deliberately absent.** The claims below about other systems
are from memory and were not checkable offline while this file was written.
Every named system must be re-checked against the literature, and the
"related work" table filled in with real citations, before submission.
Nothing in this file is load-bearing for the Lean development: the theorems
stand on their own.

## 1. What LeanASP is

A stdlib-only Lean 4 development of the propositional stable-model semantics
and its standard characterisations, with executable definitions throughout
and no `sorry`:

| Layer | Content | Headline theorem |
| --- | --- | --- |
| Core | reduct, `leastModel`, `IsStableModel`, enumerators | `stableModels_correct` |
| Theorems | support, minimality, antichain, GL in minimality form | `stable_supported_strong`, `stable_minimal_model`, `stable_iff_minimal_reduct` |
| Completion | supported models, tightness | `stable_of_supportedModel_tight` (Fages) |
| Formula | Clark completion as formulas | `stable_iff_sat_completion_of_tight` |
| LoopFormulas | loop formulas, unfounded-set form | `stable_iff_sat_completion_loopFormulas` |
| Dependency | dependency graph, loops (strict and reflexive) | `stable_iff_sat_completion_strictLoops` (Lin–Zhao) |
| HT | here-and-there logic, equilibrium models | `equilibrium_iff_stable` (Pearce) |
| StrongEquivalence | strong equivalence | `stronglyEquiv_iff_htEquiv` (Lifschitz–Pearce–Valverde) |
| Modularity | positive programs, constraints, splitting | `splitting_theorem` (Lifschitz–Turner) |
| Disjunctive | disjunctive heads, minimal models | `dstable_iff_stable`, `equilibrium_iff_dstable` |
| Extensions | choice, cardinality, weight, arbitrary aggregates | `htEval_atLeastW`, `htEval_atMostW`, `htEval_aggFormula`, `equilibrium_choiceOn` |
| FirstOrder | variables, many-sorted grounder | `mem_ground_iff`, `safe_head_args` |
| Alternating | alternating fixpoint, well-founded approximation | `stableModelsWF_correct`, `wellFounded_sound` |
| Certificate | derivation certificates, `asp_check` | `stable_of_derivation` |
| Interner | renaming invariance | `stable_mapAtoms` |

Everything is executable: `Program.stableModelsFast` enumerates answer sets,
`equilibriumModels` does the same for arbitrary formula sets, and
`Program.toClingo` exports the program so the answer sets can be compared
with a real solver (`scripts/crosscheck.sh` does exactly that, and currently
agrees with `clingo` on every example that LeanASP is able to enumerate).

## 2. The three kinds of work this is *not*

**Verified solving.** A verified ASP solver would formalise conflict-driven
search — propagation, nogood learning, restarts — and prove that what the
search returns is a stable model and that exhausting the search space means
there are none. That is the ASP analogue of a verified SAT solver, and it is
a much larger undertaking than a semantics formalisation. LeanASP's
`stableModelsFast` is a specification-level enumerator: correct
(`stableModelsFast_correct`), and exponential by construction.

**Certified answers from an unverified solver.** The scalable alternative to
a verified solver is proof logging: let `clingo` do the work, have it emit a
certificate, and check the certificate with a small verified checker. This
is well established for SAT (DRAT-style proofs and verified checkers) and
has been developed for ASP as well. LeanASP has the *positive* half of that
story — `checkDeriv` and `stable_of_derivation` verify a derivation
certificate for a claimed answer set, and `asp_check` produces the
certificate itself. Exhaustiveness is available too, but only by evaluation
(`not_stable_of_not_enumerated` plus the enumerator's completeness), which
re-runs the exponential search inside the kernel. A *succinct* refutation
object — the thing proof logging is actually about — is missing.

**Verification of programs, rather than of the semantics.** Tools in the
`anthem` line verify that a tight ASP program meets a first-order
specification by translating to classical logic (via the completion) and
discharging the result with automated provers. That is a proof *about a
particular program*, resting on the completion theorem. LeanASP proves the
completion theorem itself (`stable_iff_sat_completion_of_tight`), and lifts
it off tightness with loop formulas (`stable_iff_models_and_loops'`), which
is the piece such a tool needs when the program is not tight.

## 3. Dimensions on which formalisations differ

Any comparison table should be organised by these, not by prover:

1. **Semantic coverage.** Normal programs only, or disjunctive, choice,
   aggregates? LeanASP: normal, disjunctive, choice, cardinality and weight
   bounds, the last three through equilibrium logic.
2. **Ground or first-order.** Is grounding formalised, or assumed? LeanASP
   grounds, many-sortedly, and proves the grounder complete for the intended
   instances (`ground_complete`) and safety meaningful (`safe_head_args`).
3. **Executability.** Are the definitions computable, and is the executable
   version proved equal to the declarative one? LeanASP: yes, twice over —
   `leastModelFast_equiv` and `stableModelsFast_correct`.
4. **Certification.** Can the development check an answer produced elsewhere?
   LeanASP: yes for membership, no for exhaustiveness (see §2).
5. **Library dependency.** LeanASP uses the Lean 4 core library only. That
   costs some lemmas (`mem_eraseDups` is proved here because core defines
   `eraseDups` without a membership lemma) and buys a development that
   builds in seconds with no version pinning beyond the toolchain.
6. **Semantic route.** Fixpoint (reduct + least model), minimality
   (⊆-minimal model of the reduct), or logical (equilibrium models of HT).
   LeanASP proves all three agree, which is what makes the extensions cheap:
   each new construct is a formula, and the semantics comes for free.

## 4. Honest gaps

* **No succinct exhaustiveness certificates.** See §2: exhaustiveness holds
  by evaluation, not by a small checkable object.
* **Aggregates are unrestricted, but expanded.** `aggFormula` is Ferraris'
  encoding of an arbitrary aggregate, faithful in HT
  (`htEval_aggFormula`); it enumerates the sub-collections of the domain, so
  it is exponential in the aggregate's arity. Nothing here computes with
  aggregates symbolically, as a solver would.
* **No complexity results.** Nothing here says answer-set existence is
  Σᵖ₂-complete for disjunctive programs, or NP-complete for normal ones.
* **No proof that grounding is semantics-preserving with respect to a
  first-order semantics**, because no first-order semantics is given:
  grounding *is* the definition here, as in the standards.
* **Splitting is for normal programs.** `splitting_theorem` is not stated for
  the disjunctive layer, and there is no uniform-equivalence counterpart to
  `stronglyEquiv_iff_htEquiv`.
* **Performance is specification-level.** The interner (`Program.intern`),
  the early-exit least model (`leastModelFast`) and the well-founded window
  (`stableModelsWF`) are all proved sound, and propagation alone decides
  stratified programs — but what remains is still a subset enumeration, with
  no propagation *during* search and no learning.

## 5. What to do before submitting

1. Replace §2 and §3 with real citations; check in particular whether an
   Isabelle/HOL or Coq development already covers the completion and
   loop-formula theorems, and cite it either way.
2. Decide whether the contribution is framed as *the first end-to-end chain*
   (reduct → completion → loop formulas → HT → extensions → grounding) in one
   library, or as *the Lean 4 entry point* for ASP. The first is the stronger
   claim and needs §5.1 done properly.
3. Report the `clingo` cross-check as evidence, with the table produced by
   `scripts/crosscheck.sh`.
