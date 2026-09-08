# Related work

**Correction to the earlier note in this file: prior formalizations of the
stable-model semantics do exist.** Two of them, both discovered by searching
GitHub for repositories *by proof-assistant language* — the channel that finds
formalization artifacts, which the literature databases had missed. They
overlap the here-and-there layer of LeanASP directly. What they do not cover
is stated precisely below, because that is what the novelty claim rests on.

## 1. Direct overlap: two existing formalizations of stable models

### 1.1 `here-and-there-agda` — Jan Heuer (Agda)

<https://github.com/janheuer/here-and-there-agda> — created 2021-06-22, last
updated 2025-05-25, 40 files. Software artifact; no accompanying publication
was found. Bibliography cites Cabalar & Ferraris (TPLP 2007) and Ferraris
(2005).

Covers:

* the logic of here-and-there: interpretations, models, tautologies,
  equivalences, persistence;
* logic programs as normal forms of HT — nested, double-negation,
  disjunctive-conjunctive, simple disjunctive-conjunctive;
* equilibrium models;
* **answer sets via the Ferraris reduct on arbitrary propositional
  formulas**, minimal classical models, and the equivalence with equilibrium
  models;
* strong equivalence, in **one direction only**: `ht equivalence implies
  strong equivalence`.

Leaves open, explicitly, in `Equilibrium/StrongEquivalence.agda`: the converse
direction. The file says "currently this is still incomplete as some more
helper theorems are needed", the key lemma `≢HT→≢SEQ` is an unfilled hole, and
a comment notes that "adapting the proof from Lifschitz et al. 2001 requires
more work on converting interpretations to formulas".

*That is exactly the construction LeanASP carries out* —
`not_stronglyEquiv_of_ht` builds the separating context (the facts of `T`, or
the atoms of `H` plus a clique on `T \ H` that leaves only two candidate
here-worlds), and `stronglyEquiv_iff_htEquiv` closes both directions.

### 1.2 `ht_asp_lean` — Robin Proeckl (Lean 4)

<https://github.com/RoProe/ht_asp_lean> — created 2026-05-14, last updated
2026-08-11, 23 files, Lean 4.31.0-rc2 on Mathlib. Accompanies the bachelor's
thesis *Formalisation of the connection between Here-and-There Logic and
Answer Set Programming in Lean* (Robin Proeckl, Artificial Intelligence
Group).

Covers: the Gelfond–Lifschitz reduct, classical and stable models for normal
non-disjunctive propositional programs, HT syntax and semantics with
persistence, equilibrium models, and the single main theorem

```lean
theorem isStableModel_iff_isEquilibriumModel (I : Interpretation α) (P : Program α) :
    IsStableModel I P ↔ IsEquilibriumModel I P.toTheory
```

plus uniqueness of the minimal model of a reduct, some HT tautologies, and
worked examples. **This is the same statement as LeanASP's
`equilibrium_iff_stable`, in the same prover, four months earlier.** It is a
bachelor's thesis artifact: one theorem and its supporting lemmas, on Mathlib.

## 2. Scope, side by side

| | Heuer (Agda) | Proeckl (Lean 4) | LeanASP |
| --- | --- | --- | --- |
| Reduct, stable models | yes (Ferraris, formulas) | yes (normal programs) | yes |
| HT logic, equilibrium models | yes | yes | yes |
| Stable = equilibrium | yes | yes | `equilibrium_iff_stable` |
| Strong equivalence | one direction | — | **both** (`stronglyEquiv_iff_htEquiv`) + decision procedure |
| Clark completion, Fages | — | — | `stable_of_supportedModel_tight` |
| Loop formulas, Lin–Zhao | — | — | `stable_iff_sat_completion_strictLoops` |
| Dependency graph, loops | — | — | `exists_loop_closed` |
| Disjunctive programs | via Ferraris reduct on formulas | — | `dstable_iff_stable`, `equilibrium_iff_dstable` |
| Choice, cardinality, weight, aggregates | — | — | `htEval_atLeastW`, `htEval_aggFormula` |
| Splitting theorem | — | — | `splitting_theorem` |
| Alternating fixpoint, well-founded | — | — | `wellFounded_sound` |
| First-order syntax, grounder | — | — | `ground_complete`, `safe_head_args` |
| Executable enumerators, proved correct | — | — | `stableModelsWF_correct` |
| Derivation certificates, tactic | — | — | `stable_of_derivation`, `asp_check` |
| Cross-checked against clingo | — | — | `scripts/crosscheck.sh` |
| Library dependency | Agda stdlib | Mathlib | Lean 4 core only |

## 3. The claim this supports

Not "the first formalization of the stable model semantics" — that is taken,
twice. What survives, and is checkable against the table:

* **the first mechanization of the completion/loop-formula chain** — Fages'
  theorem and Lin–Zhao, in either the unfounded-set or the genuine-loop form;
* **the first mechanized proof of strong equivalence in both directions**, the
  direction the Agda development leaves open;
* the first mechanization of the splitting theorem and of the alternating
  fixpoint / well-founded approximation for ASP;
* the only one of the three that is executable end to end — enumerators proved
  correct, a grounder, and answer sets checked against `clingo` atom for atom;
* the only one with no library dependency beyond the Lean core.

## 4. Mechanized neighbours, not ASP

* **Stratified Datalog and Program Analysis** — Anders Schlichtkrull, René
  Rydhof Hansen, Flemming Nielson. Archive of Formal Proofs, 2024-09-01.
  <https://www.isa-afp.org/entries/Stratified_Datalog.html>. Isabelle/HOL;
  least solutions for stratified Datalog, applied to the Bit-Vector Framework.
  Stratified negation only — the case where the least model is the unique
  answer set. Their abstract claims the first such formalization in Isabelle.
* **A Formalization of the Semantics of Functional-Logic Programming in
  Isabelle** — Francisco López Fraguas, Stephan Merz, Juan Rodríguez Hortalá.
  TPHOLs 2009 emerging trends; arXiv:0908.0494. The CRWL calculus; not ASP.

## 5. Verification *of* ASP programs, resting on the completion

Automated provers rather than a proof-assistant kernel; they take the
completion theorem as given, which LeanASP proves.

* **Verification of Locally Tight Programs** — Jorge Fandinno, Vladimir
  Lifschitz, Nathan Temple. arXiv:2204.10789; journal version **Locally Tight
  Programs**, TPLP 2024.
* **External Behavior of a Logic Program and Verification of Refactoring** —
  Jorge Fandinno, Zachary Hansen, Yuliya Lierler, Vladimir Lifschitz, Nathan
  Temple. TPLP (ICLP 2023); arXiv:2305.17485.
* **Relating Answer Set Programming and Many-sorted Logics for Formal
  Verification** — Zachary Hansen. ICLP 2024, EPTCS 416, 332–344;
  arXiv:2502.09230.
* **Tools and Methodologies for Verifying Answer Set Programs** — Zach Hansen.
  ICLP 2022 doctoral consortium, EPTCS 364, 211–216; arXiv:2208.03096.
* Background for the completion result: **Fages' Theorem and Answer Set
  Programming** — Yuliya Lierler, Esra Erdem, Vladimir Lifschitz, 2000;
  arXiv:cs/0003042.

## 6. Certification and proof logging

* **Towards a Certifying Grounder** — Daimy Van Caudenberg, Alexander Ek,
  Carlos Cantero, Bart Bogaerts. ICLP 2026, EPTCS 450, 309–324;
  arXiv:2607.21199. CertiFOX: proof format, certifying grounder GroundFOX,
  checker CheckFOX. The mirror image of LeanASP's grounder: they certify a
  fast grounder's output, LeanASP's is correct by construction and slow.
* **Certified MaxSAT Preprocessing** — Hannes Ihalainen, Andy Oertel, Yong
  Kiam Tan, Jeremias Berg, Matti Järvisalo, Jakob Nordström;
  arXiv:2404.17316. VeriPB proof logging with the verified CakePB checker —
  the shape a certified-ASP pipeline would take, and the reason the missing
  succinct exhaustiveness certificate matters.

## 7. Method, and what is still unchecked

Worked: the arXiv API, the AFP website, OpenAlex, Crossref, and the GitHub
search API. Failed: two deep-search services (server timeouts), DBLP
(anti-bot), Google and DuckDuckGo (blocked), Semantic Scholar (429 without an
API key).

Checks that came back empty, and are therefore evidence:

1. arXiv abstract search — `"answer set programming"` with any of
   `Isabelle/HOL`, `Coq`, `Lean 4`, `Agda`, `interactive theorem prover`: zero
   results. **Both formalizations above are unpublished, which is why.**
2. AFP topic pages and a code search over the AFP devel mirror for
   "Gelfond Lifschitz": nothing.
3. The Coq/Rocq opam archive (588 released packages): no ASP, Datalog or
   logic-programming package.
4. Mathlib4 (8513 modules): nothing on logic programming or nonmonotonic
   reasoning.
5. GitHub repository search by language: `"answer set programming"` finds one
   Lean repo and one Agda repo (§1) and nothing in Coq or Isabelle;
   `"stable model"`, `"here-and-there"`, `"equilibrium logic"` add nothing
   further.

Still unchecked: Springer LNCS/LNAI, AAAI and IJCAI proceedings were reached
only through OpenAlex and Crossref keyword search, whose relevance ranking is
poor for this query. A formalization published in those venues without a
public repository would still be missed, though §1 suggests the artifacts
travel by repository rather than by paper.
