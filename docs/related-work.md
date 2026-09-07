# Related work — what the search actually established

**Headline: no evidence was found that the stable model semantics has ever
been formalized in an interactive theorem prover.** The evidence is strong
but not conclusive; §4 says exactly where it stops.

Every citation below was read from a primary source (AFP entry page, arXiv
API record) during the search. Nothing here is from memory.

## 1. The closest mechanized neighbour

**Stratified Datalog and Program Analysis** — Anders Schlichtkrull, René
Rydhof Hansen, Flemming Nielson. Archive of Formal Proofs, 2024-09-01.
<https://www.isa-afp.org/entries/Stratified_Datalog.html>

Isabelle/HOL formalization of stratified Datalog, the existence of least
solutions for any stratified program, and an application to the Bit-Vector
Framework for program analysis. The abstract states it is "the first such
formalization in Isabelle to the best of our knowledge".

*Relation to LeanASP.* Stratified negation only — where the least solution is
the unique answer set, so the Gelfond–Lifschitz reduct never has to be taken
and the question of multiple answer sets never arises. No completion, no loop
formulas, no here-and-there, no disjunction, no choice, no grounder. It is the
right entry to cite as prior mechanized work on logic programming with
negation, and the right one to distinguish from.

Also mechanized, and further away: **A Formalization of the Semantics of
Functional-Logic Programming in Isabelle** — Francisco López Fraguas, Stephan
Merz, Juan Rodríguez Hortalá. TPHOLs 2009 emerging trends; arXiv:0908.0494.
The CRWL calculus for call-time-choice functional-logic programming; not ASP.

## 2. Verification *of* ASP programs, resting on the completion

This line uses automated provers, not a proof-assistant kernel, and takes the
completion theorem as given rather than proving it. LeanASP proves that
theorem (`stable_iff_sat_completion_of_tight`) and lifts it off tightness
with loop formulas (`stable_iff_sat_completion_strictLoops`).

* **Verification of Locally Tight Programs** — Jorge Fandinno, Vladimir
  Lifschitz, Nathan Temple. TPLP; arXiv:2204.10789. Extends completion to
  programs with arithmetic, input and auxiliary predicates, and weakens
  tightness to *local* tightness; `anthem-p2p` verifies equivalence of
  locally tight programs.
* **External Behavior of a Logic Program and Verification of Refactoring** —
  Jorge Fandinno, Zachary Hansen, Yuliya Lierler, Vladimir Lifschitz, Nathan
  Temple. TPLP (ICLP 2023); arXiv:2305.17485.
* **Relating Answer Set Programming and Many-sorted Logics for Formal
  Verification** — Zachary Hansen. ICLP 2024, EPTCS 416, 332–344;
  arXiv:2502.09230. Semantics via translation into here-and-there and
  many-sorted first-order logic, to bypass grounding.
* **Tools and Methodologies for Verifying Answer Set Programs** — Zach
  Hansen. ICLP 2022 doctoral consortium, EPTCS 364, 211–216; arXiv:2208.03096.
* Classical background for the completion result itself: **Fages' Theorem and
  Answer Set Programming** — Yuliya Lierler, Esra Erdem, Vladimir Lifschitz,
  2000; arXiv:cs/0003042.

## 3. Certification and proof logging

* **Towards a Certifying Grounder** — Daimy Van Caudenberg, Alexander Ek,
  Carlos Cantero, Bart Bogaerts. ICLP 2026, EPTCS 450, 309–324;
  arXiv:2607.21199. CertiFOX: a proof format for grounding derivations, the
  certifying grounder GroundFOX, and the independent checker CheckFOX, for
  first-order model expansion over finite domains. The closest work to
  LeanASP's grounder, from the opposite direction: they certify an efficient
  grounder's output, LeanASP's grounder is correct by construction and slow.
* **Certified MaxSAT Preprocessing** — Hannes Ihalainen, Andy Oertel, Yong
  Kiam Tan, Jeremias Berg, Matti Järvisalo, Jakob Nordström; arXiv:2404.17316.
  VeriPB pseudo-Boolean proof logging with the formally verified CakePB
  checker. Cite as the shape a certified-ASP pipeline would take, and as the
  reason LeanASP's missing piece (a succinct exhaustiveness certificate)
  matters.

## 4. Where the search stops — do these by hand

Search infrastructure available in this session: the arXiv API and the AFP
website worked; two deep-search services timed out, DBLP is behind anti-bot
protection, Google and DuckDuckGo blocked automated queries, and Semantic
Scholar rate-limited.

What was actually checked, and what it means:

1. **arXiv, abstract search**: `"answer set programming"` together with any
   of `Isabelle/HOL`, `Coq`, `Lean 4`, `Agda`, `interactive theorem prover`
   returns **zero** results.
2. **AFP topic pages** for Computer science/Artificial intelligence,
   Computer science/Semantics and reasoning and Logic/General logic: no
   entry on ASP or the stable model semantics.
3. **Code search over the AFP devel mirror** (`isabelle-prover/mirror-afp-devel`)
   for "Gelfond Lifschitz": **no results**; for "stable model semantics
   answer set": only unrelated fuzzy matches.

Not checked, and therefore still open:

* Venues not mirrored on arXiv — Springer LNCS/LNAI (JELIA, LPNMR, CILC),
  AAAI, IJCAI, and pre-2010 ICLP proceedings. A Coq or Isabelle ASP
  formalization published only there would not have shown up.
* Coq/Rocq, Lean, Agda, HOL4 and PVS library indexes were not enumerated the
  way the AFP was. The Rocq Package Index and the Lean/Mathlib4 sources are
  each one afternoon of checking.
* ASP-specific proof logging: whether any ASP solver emits certificates for
  answer sets *and* for exhaustiveness. The Bogaerts group's work on
  certifying grounding suggests this is active; the solving half was not
  located.
* Mechanization of the specific theorems — Fages, Lin–Zhao, strong
  equivalence, splitting, alternating fixpoint — was searched only through
  the three channels above.

**How to phrase the claim until §4 is closed.** "We are not aware of a prior
formalization of the stable model semantics in an interactive theorem prover;
the closest mechanized work is the Isabelle formalization of stratified
Datalog [AFP 2024], which covers the case where the least model is the unique
answer set." That is defensible on the evidence collected here, and it does
not overclaim.
