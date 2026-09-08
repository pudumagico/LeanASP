# Related work: findings, evidence, and search log

Compiled 2026-09-07/08 for the LeanASP paper. Everything here was read from a
primary source — repository, AFP entry page, arXiv API record, or package
index — during the search. Nothing is from memory. §8 lists the exact queries
so the whole thing can be re-run.

---

## 0. Summary

**Two prior formalizations of the stable-model semantics exist, one of them in
Lean 4.** Neither is published, which is why every literature database
returned nothing; both were found by searching GitHub *by proof-assistant
language*, the channel through which formalization artifacts actually travel.

They cover the here-and-there layer. They do not cover the completion, loop
formulas, splitting, the alternating fixpoint, grounding, extensions, or
executable solving. One of them explicitly leaves open the direction of strong
equivalence that LeanASP proves.

The claim to make is therefore **not** "the first formalization of the stable
model semantics" (§3 gives the one that survives).

---

## 1. Prior formalizations that overlap LeanASP

### 1.1 `here-and-there-agda` — Jan Heuer (Agda)

<https://github.com/janheuer/here-and-there-agda>
Created 2021-06-22, last push 2025-05-25, 40 files, 5 stars, no licence.
Software artifact; no accompanying publication found (§7.1). Its bibliography
cites Cabalar & Ferraris, *Propositional theories are strongly equivalent to
logic programs*, TPLP 7(6):745–759, 2007, doi:10.1017/S1471068407003110, and
Ferraris, *Answer Sets for Propositional Theories*, LPNMR 2005.

Modules and what they contain, from the repository's own README and sources:

* `Formula/` — formulas, theories, languages, substitution, and the classes of
  logic programs (nested, double-negation, disjunctive-conjunctive, simple
  disjunctive-conjunctive) as normal forms;
* `Classical/` — classical interpretations, models, tautologies;
* `HereAndThere/` — HT interpretations and models, properties, equivalences,
  tautologies, and the equivalence of theories with logic programs;
* `Equilibrium/` — equilibrium models; strong equivalence;
* `AnswerSet/` — the Ferraris reduct on arbitrary propositional formulas,
  answer sets as minimal classical models of the reduct, and the equivalence
  with equilibrium models.

**What it leaves open.** `Equilibrium/StrongEquivalence.agda` proves *HT
equivalence implies strong equivalence* and stops. Quoting the file: "2)
strong equivalence implies ht equivalence — incomplete — the below code
provides a first outline … currently this is still incomplete as some more
helper theorems are needed". The key lemma is an unfilled hole,

```agda
-- ≢HT→≢SEQ : {f g : F} → (f ≡HT g → Ø) → (f ≡SEQ g → Ø)
-- adapting the proof from Lifschitz et al. 2001 requires more work on
-- converting interpretations to formulas
-- ≢HT→≢SEQ {f} {g} f≢HTg = {!!}
```

and the corollary that depends on it is commented out. This is exactly the
construction LeanASP performs in `not_stronglyEquiv_of_ht`: from a
distinguishing HT model, build the separating context — the facts of `T` when
`T` is not a classical model of the other program, otherwise the atoms of `H`
plus a clique on `T \ H`, which leaves exactly two candidate here-worlds.

### 1.2 `ht_asp_lean` — Robin Proeckl (Lean 4)

<https://github.com/RoProe/ht_asp_lean>
Created 2026-05-14, last push 2026-08-11, 23 files, Lean 4.31.0-rc2, Mathlib
pinned at commit `8d619ddf…` (June 2026), no licence. Accompanies the
bachelor's thesis *Formalisation of the connection between Here-and-There
Logic and Answer Set Programming in Lean* (Robin Proeckl, Artificial
Intelligence Group).

Main theorem, from its README:

```lean
theorem isStableModel_iff_isEquilibriumModel (I : Interpretation α) (P : Program α) :
    IsStableModel I P ↔ IsEquilibriumModel I P.toTheory
```

for normal, non-disjunctive propositional programs over an arbitrary atom
type. Supporting files: the Gelfond–Lifschitz reduct and stable models; HT
syntax, semantics and persistence; equilibrium models; the translation and
connecting lemmas. Outside the main import graph: uniqueness of the minimal
model of a reduct ("Theorem 1 of Gelfond and Lifschitz"), HT tautologies
(excluded middle in two forms, double negation elimination, monotonicity),
worked examples, and an experimental computable `foldConj`.

**This is the same statement as LeanASP's `equilibrium_iff_stable`, in the
same prover, four months earlier.** It is a bachelor's-thesis artifact: one
theorem with its supporting lemmas, on Mathlib.

---

## 2. Scope, side by side

| | Heuer (Agda) | Proeckl (Lean 4) | LeanASP |
| --- | --- | --- | --- |
| Reduct, stable models | yes (Ferraris, formulas) | yes (normal programs) | yes |
| HT logic, equilibrium models | yes | yes | yes |
| Stable = equilibrium | yes | yes | `equilibrium_iff_stable` |
| Strong equivalence | one direction | — | **both** (`stronglyEquiv_iff_htEquiv`) + `seEquivOn` decision procedure |
| Clark completion, Fages | — | — | `stable_of_supportedModel_tight`, `stable_iff_sat_completion_of_tight` |
| Loop formulas, Lin–Zhao | — | — | `stable_iff_sat_completion_loopFormulas`, `stable_iff_sat_completion_strictLoops` |
| Dependency graph, genuine loops | — | — | `exists_loop_closed`, `IsLoopStrict` |
| Disjunctive programs | via Ferraris reduct | — | `dstable_iff_stable`, `equilibrium_iff_dstable` |
| Choice, cardinality, weight | — | — | `equilibrium_choiceOn`, `htEval_atLeastW`, `htEval_atMostW` |
| Arbitrary aggregates | — | — | `htEval_aggFormula` (Ferraris encoding) |
| Splitting theorem | — | — | `splitting_theorem` |
| Constraints only filter | — | — | `stable_constraints_iff` |
| Alternating fixpoint, well-founded | — | — | `wellFounded_sound`, `stableModelsWF_correct` |
| First-order syntax, grounder, safety | — | — | `ground_complete`, `safe_head_args` |
| Executable enumerators, proved correct | — | — | `stableModels_correct`, `stableModelsFast_correct` |
| Derivation certificates, tactic | — | — | `stable_of_derivation`, `asp_check` |
| Renaming invariance, interning | — | — | `stable_mapAtoms` |
| Cross-checked against a solver | — | — | `scripts/crosscheck.sh`, atom for atom |
| Library dependency | Agda stdlib | Mathlib | Lean 4 core only |
| Axiom footprint | not checked | not checked | `propext`, `Quot.sound` |

---

## 3. The claim this supports

* **First mechanization of the completion/loop-formula chain**: Fages'
  theorem, and Lin–Zhao in both the unfounded-set form and the genuine-loop
  form with the terminal-SCC construction.
* **First mechanized proof of strong equivalence in both directions** — the
  direction §1.1 leaves open.
* First mechanization of the splitting theorem and of the alternating
  fixpoint / well-founded approximation for ASP.
* The only one of the three that is executable end to end: enumerators proved
  correct, a many-sorted grounder, and answer sets checked against `clingo`
  atom for atom.
* The only one with no dependency beyond the Lean core.

Suggested phrasing: *"The stable-model semantics has been formalized before —
in Agda [Heuer] and, concurrently with this work, in Lean 4 [Proeckl] — in
both cases up to the correspondence with equilibrium models. We extend the
mechanized theory to the completion, loop formulas, splitting, the alternating
fixpoint, and the language extensions, prove strong equivalence in the
direction left open by [Heuer], and make the whole development executable and
solver-checked."*

---

## 4. Mechanized neighbours that are not ASP

* **Stratified Datalog and Program Analysis** — Anders Schlichtkrull, René
  Rydhof Hansen, Flemming Nielson. Archive of Formal Proofs, 2024-09-01.
  <https://www.isa-afp.org/entries/Stratified_Datalog.html>. Isabelle/HOL:
  stratified Datalog, existence of least solutions, applied to the Bit-Vector
  Framework. Stratified negation only — the case where the least model is the
  unique answer set. Abstract claims the first such formalization in Isabelle.
* **A Formalization of the Semantics of Functional-Logic Programming in
  Isabelle** — Francisco López Fraguas, Stephan Merz, Juan Rodríguez Hortalá.
  TPHOLs 2009 emerging trends; arXiv:0908.0494. The CRWL calculus for
  call-time-choice functional-logic programming.

---

## 5. Verification *of* ASP programs, resting on the completion

Automated provers rather than a proof-assistant kernel; the completion
theorem is assumed, and LeanASP proves it.

* **Verification of Locally Tight Programs** — Jorge Fandinno, Vladimir
  Lifschitz, Nathan Temple. arXiv:2204.10789; journal version **Locally Tight
  Programs**, TPLP, 2024. Completion for programs with arithmetic, input and
  auxiliary predicates; tightness weakened to local tightness; `anthem-p2p`.
* **External Behavior of a Logic Program and Verification of Refactoring** —
  Jorge Fandinno, Zachary Hansen, Yuliya Lierler, Vladimir Lifschitz, Nathan
  Temple. TPLP (ICLP 2023); arXiv:2305.17485.
* **Relating Answer Set Programming and Many-sorted Logics for Formal
  Verification** — Zachary Hansen. ICLP 2024, EPTCS 416, 332–344;
  arXiv:2502.09230.
* **Tools and Methodologies for Verifying Answer Set Programs** — Zach Hansen.
  ICLP 2022 doctoral consortium, EPTCS 364, 211–216; arXiv:2208.03096.
* **Fages' Theorem and Answer Set Programming** — Yuliya Lierler, Esra Erdem,
  Vladimir Lifschitz, 2000; arXiv:cs/0003042. Background for the completion
  result LeanASP mechanizes.

---

## 6. Certification and proof logging

* **Towards a Certifying Grounder** — Daimy Van Caudenberg, Alexander Ek,
  Carlos Cantero, Bart Bogaerts. ICLP 2026, EPTCS 450, 309–324;
  arXiv:2607.21199. CertiFOX: a proof format for grounding derivations, the
  certifying grounder GroundFOX, and the checker CheckFOX, for first-order
  model expansion over finite domains. The mirror image of LeanASP's grounder
  — they certify a fast grounder's output; LeanASP's is correct by
  construction and slow.
* **Certified MaxSAT Preprocessing** — Hannes Ihalainen, Andy Oertel, Yong
  Kiam Tan, Jeremias Berg, Matti Järvisalo, Jakob Nordström; arXiv:2404.17316.
  VeriPB pseudo-Boolean proof logging with the formally verified CakePB
  checker. The shape a certified-ASP pipeline would take, and the reason the
  missing succinct exhaustiveness certificate matters.

---

## 7. Checks that came back empty — this is the evidence

1. **arXiv**, abstract search: `"answer set programming"` together with any of
   `Isabelle/HOL`, `Coq`, `Lean 4`, `Agda`, `interactive theorem prover` →
   **0 results**. Explained by §1: neither formalization is published.
2. **Archive of Formal Proofs**: topic pages for Computer science/Artificial
   intelligence, Computer science/Semantics and reasoning, and Logic/General
   logic list no ASP entry; a code search over `isabelle-prover/mirror-afp-devel`
   for "Gelfond Lifschitz" → **no results**.
3. **Coq/Rocq opam archive** (`coq/opam-coq-archive`, `released/packages`):
   **588 packages**, none matching asp / answer / datalog / logic-prog /
   prolog / nonmono / stable.
4. **Mathlib4** (`Mathlib.lean`): **8513 modules**, none matching datalog /
   answerset / logicprogram / prolog / nonmonotonic / stablemodel.
5. **GitHub repository search by language**: `"answer set programming"` →
   1 Lean repo (§1.2), 1 Agda repo (§1.1), **0 in Coq, 0 in Isabelle**;
   `"stable model" language:Lean` → the same Lean repo; `"here-and-there"
   language:Coq`, `"equilibrium logic" language:Agda`, `"answer set"
   language:Isabelle` → **0**.

### 7.1 Search for a publication behind the Agda artifact

arXiv author search for Heuer in `cs.LO`, and OpenAlex searches combining
"here-and-there" with "Agda" and with the author name, returned nothing
matching. Treat it as an unpublished software artifact and cite the
repository with its commit date.

---

## 8. Reproducible search log

Dates: 2026-09-07 and 2026-09-08. Channels that worked: arXiv API, AFP
website, OpenAlex, Crossref, GitHub REST API, raw.githubusercontent.

```bash
# 1. arXiv: ASP together with any proof assistant  →  0 results
curl 'http://export.arxiv.org/api/query?search_query=abs:"answer set programming"
   AND (abs:"Isabelle/HOL" OR abs:"Coq" OR abs:"Lean 4" OR abs:"Agda"
   OR abs:"interactive theorem prover")&max_results=20'

# 2. arXiv: the anthem line (this is what ASP+"proof assistant" does return)
curl 'http://export.arxiv.org/api/query?search_query=all:"answer set programming"
   AND (all:"Isabelle" OR all:"Coq" OR all:"Lean 4" OR all:"proof assistant")'

# 3. AFP topic pages
curl https://www.isa-afp.org/topics/computer-science/artificial-intelligence/
curl https://www.isa-afp.org/topics/computer-science/semantics-and-reasoning/
curl https://www.isa-afp.org/topics/logic/general-logic/

# 4. Coq/Rocq opam archive: 588 packages, no ASP
curl -L https://api.github.com/repos/coq/opam-coq-archive/contents/released/packages

# 5. Mathlib4: 8513 modules, nothing on logic programming
curl -L https://raw.githubusercontent.com/leanprover-community/mathlib4/master/Mathlib.lean

# 6. The search that actually found the prior art
for lang in Lean Coq Isabelle Agda; do
  curl -L "https://api.github.com/search/repositories?q=%22answer+set+programming%22+language:$lang"
done
```

Channels that failed, so that nobody repeats them: two deep-search services
(server silent for 41 and 34 minutes, then aborted); DBLP (Anubis anti-bot
challenge, from both the scraper and `curl`); Google (JavaScript required);
DuckDuckGo HTML endpoint (captcha after the first query); Semantic Scholar
(HTTP 429 without an API key — a batch of eight queries returned one
irrelevant hit and seven failures). OpenAlex answers, but its
`title_and_abstract.search` is fuzzy enough to match "Isabelle" as a first
name and "Lean" as lean manufacturing; only its quoted-phrase boolean queries
were usable.

---

## 9. Still unchecked

Springer LNCS/LNAI (JELIA, LPNMR, CILC), AAAI and IJCAI proceedings were
reached only through OpenAlex and Crossref keyword search, whose ranking is
poor for this query; DBLP, which would have been the right tool, was
unreachable. A formalization published in those venues *without* a public
repository would still be missed. The two artifacts found here both travel by
repository rather than by paper, which is weak evidence that the repository
channel is the one that matters.

One afternoon with a browser on DBLP and Google Scholar closes this.
