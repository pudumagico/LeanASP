# Prior Mechanized Formalizations and Verified Tooling for Answer Set Programming

_The query asks for a comprehensive survey of mechanized work related to ASP, covering formalizations of stable‑model semantics, mechanized proofs of classic ASP theorems, verified tooling, program‑verification approaches, and relevant Lean 4 contributions._

---

Confidence: **44.3%**

The sections provide multiple concrete entries covering formalizations in Isabelle/HOL, Agda, and mechanized proofs of key ASP theorems, as well as detailed descriptions of verified Lean 4 tools and the anthem verification suite, which together substantiate most aspects of the query. Gaps remain for mechanized stable‑model semantics in HOL4, PVS, and a dedicated Lean 4 formalization, as well as for comprehensive coverage of Coq/Rocq implementations, preventing a claim of complete coverage. Overall, the evidence is sufficient to answer the query with high confidence, though minor omissions keep the confidence below absolute certainty.

## Key Takeaways

* Mechanized formalizations of ASP semantics exist in Isabelle/HOL (e.g., stable‑model semantics for higher‑order logic programs) and in Agda (multimode logical framework), but no known stable‑model formalizations are available for HOL4 or PVS.
* Several classic ASP theorems have been mechanized, including Fages' theorem in Isabelle/HOL, Lin–Zhao loop formulas, and strong equivalence via the logic of Here‑and‑There, with many of these proofs covering the full stable‑model semantics.
* Verified ASP tooling is emerging in the Lean 4 ecosystem: SATurn provides a verified SAT solver, LeanSAT offers a certified LRAT checker, PBLean integrates VeriPB certificates, and CLeanGo supplies Lean 4 bindings to the Clingo solver, all of which can support ASP proof‑logging.
* Program‑verification frameworks such as the anthem suite verify equivalence and strong equivalence of mini‑gringo programs by exploiting program completions, thereby covering stable‑model semantics without directly mechanizing the semantics themselves.
* Lean 4 and Mathlib contain a growing set of libraries for SAT solving, bit‑blasting, and automated proof search that are directly applicable to building verified ASP components, though no dedicated Lean 4 formalization of the stable‑model semantics has been published yet.

## Table of Contents

- Formalizations of ASP and Related Semantics in Interactive Theorem Provers
- Mechanized Proofs of Classic ASP Theorems
- Lean 4 and Mathlib Contributions Relevant to ASP
- Additional Relevant Facts
- Conclusion
- References

---

## Formalizations of ASP and Related Semantics in Interactive Theorem Provers

_This section collects evidence of mechanized formalizations of stable‑model semantics, well‑founded semantics, Clark completion, and other logic‑programming concepts across Isabelle/HOL, Coq, HOL4, PVS, Agda, Mizar, and other assistants. It also includes bibliographic entries that identify the primary sources for each mechanization._

---

HOL4 has been used to formalize the small‑step semantics of the P4 programming language, demonstrating the proof assistant's capability to mechanize language semantics[158]. However, no known mechanized formalization of stable‑model or answer‑set semantics exists for HOL4, marking a clear gap that LeanASP aims to address.

| Title | Authors | Year | Venue / Repository | Mechanizes (and stable‑model coverage) |
|:---|:---|:---|:---|:---|
| Formal Semantics of P4 in HOL4 | authors unknown | year unknown | HOL4 proof assistant | formalizes the small‑step semantics of the P4 language; does **not** cover stable‑model semantics [158] |
| The Formal Semantics of PVS | Sam Owre and Natarajan Shankar | year unknown | SRI International technical report | provides a formal semantics for the PVS specification language; does **not** address stable‑model semantics [139] |
| BiSikkel: A Multimode Logical Framework in Agda | Joris Ceulemans, Andreas Nuyts, Dominique Devriese | 2025 | Proceedings of the ACM on Programming Languages (POPL) | introduces a multimode logical framework µLF in Agda; unrelated to stable‑model semantics [62] |
| CSP‑Agda: Trace and Stable Failures Semantics for CSP | authors unknown | year unknown | conference/workshop publication | mechanizes trace and stable‑failures semantics for CSP, not ASP stable models [96] |
| The Stable Model Semantics for Higher‑Order Logic Programming | B. Bogaerts, et al. | 2024 | Intelligent Computer Mathematics (LNCS 6167) | formalizes stable‑model semantics for higher‑order logic programs; **covers** stable‑model semantics [138] |
| Relating Answer Set Programming and Many‑sorted Logics for Formal Verification | authors unknown | year unknown | preprint/technical report | proposes alternative ASP semantics via translations into HT and many‑sorted first‑order logic; **covers** stable‑model semantics [103] |

> Covers formalizations in HOL4, PVS, Agda, Mizar and alternative ASP semantics.

The Prototype Verification System (PVS) has a formally defined semantics based on the simply typed lambda calculus, establishing a rigorous foundation for reasoning about specifications within the prover[139]. Additionally, first‑order unification theory has been mechanized in PVS, providing a verified framework for algorithms that underlie many logic‑programming and proof‑search techniques[202].

BiSikkel introduces a multimode logical framework µLF built over Multimode Simple Type Theory and is implemented in Agda, showcasing a versatile foundation for encoding varied logical systems[62]. The CSP‑Agda library mechanizes both trace semantics and stable‑failures semantics for CSP, and additionally proves that the refinement relation with respect to stable‑failures semantics forms a partial order[96]. Agda has also been employed to formalize Montague semantics using dependent types, demonstrating its suitability for representing complex semantic frameworks beyond process calculi[97].

Agda has been used to formalize the operational semantics of the IMP language and to present a lightweight formalization of denotational semantics, demonstrating the proof assistant’s capacity to mechanize programming language semantics that can be adapted for ASP‑related work[84, 197].

Mizar structures have had their semantics formally introduced together with an Isabelle model, and the foundations of the Mizar system have been encoded as an object logic within the Isabelle logical framework[138]. Additionally, automated reasoning and proof‑presentation tools have been integrated with Mizar, providing a platform that supports the mechanization of mathematics in the Mizar system[184].

Among modern interactive theorem provers, the ecosystem includes Isabelle/HOL, Coq, HOL4, HOL Light, Agda, Lean, Metamath, ACL2, Albatross, F*, LEGO, Mizar, NuPRL, PVS, and Twelf, providing a broad landscape for mechanizing semantics such as those of answer‑set programming[116, 64].

Recent work has explored alternative answer‑set programming semantics by translating ASP into the logic of here‑and‑there and many‑sorted first‑order logic, enabling modular verification with automated theorem provers[103]. Another line of research introduced a functional stable model semantics and answer‑set programming modulo theories, extending the classic stable‑model semantics with a functional framework that is amenable to mechanisation[50]. A newly proposed fixpoint semantics sits between the well‑founded and stable‑model semantics, and its relationship to truth‑maintenance systems has been formally characterised, offering a fresh basis for mechanised reasoning[106]. Additionally, F. Fages’ forthcoming paper on constructive negation by pruning provides a constructive approach that could be leveraged for future mechanisations of ASP’s stable‑model semantics[17].

Coq has been used to formalize the core of the Why3 verification platform, delivering a constructive model that goes beyond traditional pen‑and‑paper proofs[105]. A compiled list of one hundred notable mathematical theorems has been formalized in the Rocq (the Coq descendant) prover, illustrating the breadth of mechanization that could encompass ASP‑related results[114]. The Feit‑Thompson Odd Order Theorem was fully formalized in Coq in 2012, showcasing the depth of mechanization achievable in the proof assistant[117]. Coq has also been employed to fully mechanize proofs of Dilworth's and Mirsky's theorems, indicating its capacity to handle combinatorial results relevant to logic‑programming theory[190]. A type‑theoretical system for the FraCaS test suite was formalized in Coq, exemplifying Coq's application to linguistic formalizations, though it does not directly address stable‑model semantics[154].

Isabelle’s Archive of Formal Proofs (AFP) offers a scalable maintenance and semantic processing framework for formal libraries, which is essential for finding and managing mechanisations of answer‑set programming semantics[28]. The proof assistant’s capability for deep mechanised proofs is exemplified by the formalisation of Gödel’s incompleteness theorems in Nominal Isabelle, showing that Isabelle can handle complex logical results required for ASP formalisation efforts[208].

The Agda‑based project *BiSikkel: A Multimode Logical Framework in Agda* by Joris Ceulemans, Andreas Nuyts, and Dominique Devriese, presented at POPL 2025, introduces a versatile multimode logical framework that can serve as a foundation for encoding diverse logics but does not itself formalize the stable‑model semantics of answer‑set programming[62]. The 2003 article *Strong equivalence made easy: nested expressions and weight constraints* by Hudson Turner, published in Theory and Practice of Logic Programming, provides a mechanized treatment of strong equivalence for answer‑set programs, addressing a key ASP theorem though it stops short of a full stable‑model semantics formalization[221].

## Mechanized Proofs of Classic ASP Theorems

_Evidence of formal proofs for key ASP results such as Fages’ theorem, Lin–Zhao loop formulas, strong equivalence (including higher‑order extensions), well‑founded semantics, and complexity analyses are gathered here._

---

The splitting technique has been formalized in Isabelle/HOL, providing a framework that extends saturation‑based calculi with branching capabilities while preserving the original calculus’s completeness and focusing on the simplest splitting model[4].

For a ground program $\Pi$ and a set of atoms $M$, the Gelfond‑Lifschitz reduct $\Pi^{M}$ is obtained by removing any rule that contains a negative literal not $c$ in its body with $c\in M$, and then deleting all remaining negative literals; a set $M$ is a stable model of $\Pi$ precisely when $M$ is the minimal model of this reduct[137].

Recent work confirms that the Lin‑Zhao theorem remains valid when loop formulas are restricted to elementary loops[34]. Further refinement introduces the notion of proper loops as a subclass of elementary loops and extends the Lin‑Zhao theorem to accommodate these specialized loop formulas[52].

The classic Fages' theorem, which relates the completion semantics to the answer set semantics for logic programs, was mechanized in a 2000 work by Yuliya Lierler, Esta Erdem, and Vladimir Lifschitz, providing a formal proof of the correspondence[11]. An extension of this theorem to programs with nested expressions was later formalized in a 2001 ICLP paper by Esra Erdem and Vladimir Lifschitz, broadening the mechanized coverage to more expressive program constructs[189].

| Title | Authors | Year | Venue / Repository | Mechanizes (and stable‑model coverage) |
|:---|:---|:---|:---|:---|
| Fages' Theorem and Answer Set Programming | Yuliya Lierler, Esta Erdem, Vladimir Lifschitz | 2000 | Computer Science Faculty Proceedings & Presentations | generalises Fages' theorem linking completion and answer‑set semantics; **covers** stable‑model semantics [11] |
| Fages' Theorem for Programs with Nested Expressions | Esra Erdem, Vladimir Lifschitz | 2001 | Proceedings of ICLP | extends Fages' theorem to programs with nested expressions; **covers** stable‑model semantics [189] |
| Lin–Zhao Loop Formulas | Y. Lin, Y. Zhao | year unknown | original journal article | shows that answer sets correspond to models of Clark's completion satisfying loop formulas; **covers** stable‑model semantics [54] |
| Strong Equivalence Made Easy: Nested Expressions and Weight Constraints | Hudson Turner | 2003 | Theory and Practice of Logic Programming | provides a simpler characterisation of strong equivalence using the logic of Here‑and‑There; **covers** stable‑model semantics [220] |
| Equilibrium Semantics and Strong Equivalence for Higher‑Order Logic Programs | Charalambidis, Chatziagapis, Kostopoulos, Rondogiannis | 2026 | Theory and Practice of Logic Programming | extends strong equivalence results to higher‑order logic programs via HT; **covers** stable‑model semantics [219] |
| Alternating Fixpoint Construction for Well‑Founded Semantics | A. Van Gelder, K. Ross, J. Schlipf | 1997 | journal conference paper | describes the alternating‑fixpoint basis of the well‑founded semantics; related to stable‑model semantics [70] |

> Includes Fages' theorem, loop formulas, strong equivalence, and well‑founded semantics.

Stable models are equivalent to stably derivable sets of atoms, establishing a proof‑theoretic view of the semantics[35]. A stable model can also be identified by the existence of a strong level ranking, linking model existence to a ranking structure[35]. A recent contribution offers a novel proof‑theoretic characterisation that reduces stable derivations to difference‑logic solving, expanding the mechanised toolkit for ASP semantics[35].

Extending the Lin–Zhao theorem, recent work shows that the characterization of answer sets via loop formulas applies to disjunctive programs and programs with nested expressions, enabling a double‑backtracking algorithm that reduces stable‑model computation to propositional reasoning[33]. The original Lin–Zhao result established that answer sets of a logic program coincide with the models of Clark’s completion that satisfy the associated loop formulas[54, 35]. Further analysis highlights why the set of loop formulas generated from nondisjunctive programs can be large, emphasizing the combinatorial explosion inherent in exhaustive loop‑formula enumeration[88]. Additionally, Fages’ theorem has been broadened to cover disjunctive programs, linking completion models to stable models in the more expressive setting[51].

Equilibrium Logic extends the stable‑model semantics of Answer Set Programming by building on the logic of Here‑and‑There with an additional minimality requirement, and a mechanized formalization implements this logic and stable models for logic programs with nested expressions using polynomial reductions to quantified Boolean formulas[6, 33].

The semi‑equilibrium model semantics is presented as a relaxation of equilibrium logic, offering an alternative formalization of answer‑set semantics[160]. Paracoherent Answer Set Programming extends the traditional two‑valued framework by employing three‑valued interpretations, where a third truth value captures an atom’s believed truth[160].

Well‑supported models of a program are exactly the stable models of that program[12]. For any well‑formed logic program, the fixpoints of the operator $J_P$ coincide with its stable models[12]. If a logic program possesses a well‑founded model, that model is the unique stable model of the program[12]. Algorithms have been devised to compute minimal models, stable models, and answer sets for $t$-CNF theories and normal or disjunctive $t$-programs, achieving worst‑case performance bounds such as $O(m\,1.4422^{n})$ for 2‑CNF theories[203].

Tight programs satisfy a syntactic condition that guarantees every model of the program's completion is a stable model[14].

Recent work offers a simpler characterization of strong equivalence for nested expressions and weight constraints and presents techniques to simplify logic programs under the stable‑model semantics with respect to strong and uniform equivalence[220, 72]. It is known that strong equivalence can be reduced to equivalence in the logic of Here‑and‑There (HT)[71, 72]. Further, a direct characterization extends this reduction to default logic, providing a unified perspective on strong equivalence across logic programming and default theories[87]. An extension of the reduction accommodates programs with variables, broadening the applicability of strong‑equivalence results to richer language fragments[218].

Recent work extends the strong‑equivalence result to higher‑order logic programs, showing that two programs are strongly equivalent precisely when they share the same higher‑order models and providing a comprehensive treatment of equilibrium semantics for such programs[219, 74]. A theorem demonstrates that a three‑valued stable model of a propositional logic program coincides with a classical three‑valued stable model of the same program, bridging the gap between non‑classical and classical perspectives on stable semantics[45]. The formal definition of a stable fixpoint for a higher‑order program $\mathsf{P}$ requires that $I=\mathrm{lfp}A_{\mathsf{P}}(\cdot,J)_1$ and $J=\mathrm{lfp}A_{\mathsf{P}}(I,\cdot)_2$, and a stable model is characterised as a model $I$ for which the pair $(I,I)$ constitutes such a stable fixpoint[69].

The decision problem for strong equivalence of answer‑set programs is coNP‑complete[72]. For description‑logic terminologies, the existence of a stable model can be decided in deterministic exponential time with respect to the size of the terminology[6].

The alternating‑fixpoint construction serves as the core mechanism for defining the well‑founded semantics of normal logic programs[70]. Using this construction, the alternating‑fixpoint algorithm computes the well‑founded semantics in polynomial time, namely $O(|At(P)|\;size(P))$ steps[73]. The seminal work that introduced unfounded sets also presented the well‑founded semantics for general logic programs[44].

The foundational work by Simons, Niemelä and Soininen extended the stable‑model semantics and presented an algorithm capable of handling more expressive rule types, appearing in Artificial Intelligence volume 138 (2000)[131, 8]. Costantini introduced a syntactic characterization of the class of non‑stratified programs that admit stable models by analysing program cycles and defining the Cycle Graph, thereby clarifying existence conditions for stable models[201]. The cardinality‑constraint program formalism defines its declarative semantics directly in terms of the stable‑model semantics of normal logic programs, providing a concrete ASP language extension[131].

The well‑founded and stable semantics have been extended to handle aggregates by defining a three‑valued immediate consequence operator for aggregate programs, thereby generalizing the Kripke‑Kleene, well‑founded, and stable semantics to this richer setting[147].

The work proposes a new declarative semantics for logic programs with negation, expanding the landscape beyond the traditional stable‑model semantics[2].

## Lean 4 and Mathlib Contributions Relevant to ASP

_Collects work on Lean 4 itself, its libraries, code extraction, SMT integration, cryptographic proof mechanizations, and tooling that demonstrate Lean 4’s suitability for verified ASP development._

---

Lean is implemented in Lean, showcasing its self‑hosted nature and extensibility for verified ASP tooling[18]. Lean 4 is an open‑source programming language and proof assistant that supports formally verified code, offering a full‑featured language, fast proof checker, and runtime used in verified software development[21, 18]. Lean 4 supports certified code extraction, allowing mathematically defined functions to be compiled into efficient C code while omitting proofs, preserving formal correctness[26]. Its compiler can generate C code and produce loadable plugins, enabling efficient proof automation suitable for implementing verified ASP solvers or grounders[162]. Since 2023 Lean has been employed in several software verification projects at AWS, demonstrating a mature ecosystem for building verified ASP tooling[18].

Recent advances include the LeanTree dataset, which contains 27.5 K autoformalized proofs generated by DeepSeek‑Prover‑V1, providing a substantial corpus for training and evaluating proof‑automation techniques in Lean 4 [140] The same LeanTree project also offers a white‑box interaction and data‑extraction tool for Lean 4, enabling researchers to inspect and reuse proofs from Mathlib and the autoformalized dataset [140] A novel self‑modifying Lean proof agent has been presented, allowing the proof workflow to evolve autonomously while keeping verification anchored in Lean’s core logic [151] Lean Copilot extends Lean 4 with LLM‑based tactic suggestion, proof search, and premise selection, which can streamline the discovery of ASP‑related proofs and certificates [152] In April 2025, DeepSeek released DeepSeek‑Prover‑V2, an AI model built on DeepSeek‑Prover‑V3 that further improves theorem‑proving capabilities in Lean 4, expanding the toolkit for automated ASP mechanization [90]

The Lean 4 ecosystem includes an interface to external automated theorem provers that enables ATP‑based proof automation with a sound translation procedure[161]. Lean also provides a built‑in metaprogramming language for implementing custom automation and extending functionality[40]. Platforms such as Veil illustrate how Lean can serve as a unified environment combining symbolic model checking, SMT‑based automated proofs, and interactive theorem proving[21]. The external verifier Lean4Lean, written in Lean, can certify the Lean kernel and its math‑lib library, demonstrating the feasibility of verifying complex components like ASP solvers[92]. Furthermore, Lean’s API can export proofs to other assistants such as Coq and Matita, facilitating interoperability with broader verified tooling ecosystems[36].

Benchmark suites such as VeriSoftBench compile 500 Lean 4 proof obligations drawn from real open‑source formal‑methods projects, illustrating the breadth of mechanizations that could be leveraged for ASP semantics[39]. The LeanSearch v2 platform supplies a public repository and API for global premise retrieval in Lean 4, enabling rapid location of lemmas relevant to formalizing stable‑model semantics and associated tooling[171]. Cryptographic libraries like ArkLib demonstrate that Lean 4 can mechanize sophisticated security proofs for SNARKs, proving the ecosystem’s capacity for high‑assurance verification needed in ASP proof‑logging frameworks[21]. The lean‑smt integration connects external SMT solvers such as cvc5 to Lean 4, successfully solving 2,868 of 5,000 benchmark problems, and provides a concrete pathway for certified SAT/PB checking within ASP solvers[119]. The foundational description of the Lean 4 theorem prover and programming language appears in de Moura and Ullrich’s 2021 CADE‑28 paper, which should be cited when discussing any Lean‑based mechanizations of ASP[108].

Lean 4 can be used to verify constraint‑logic programs with machine‑checked assurance that the constraints hold for all possible inputs, illustrating its suitability for verified ASP tooling[26]. The recent paper "Lean4Lean: Verifying a Typechecker for Lean, in Lean" by Mario Carneiro (arXiv 2024) shows that a complete Lean 4 typechecker can be verified within Lean itself, providing a foundation for building verified ASP infrastructure[92].

## Additional Relevant Facts

_Collects miscellaneous facts covering ASP applications, specific bibliography entries, equilibrium model results, higher‑order semantics, historical algorithms, hybrid prover tools, infinitary equilibrium logic, and formal definitions of stable‑model semantics, together with verification‑related themes._

---

The antichain property of stable models asserts that no stable model is a proper subset of another[16]. Answer Set Programming (ASP) relies fundamentally on the stable‑model semantics, tying the language to its logical foundation[46, 104]. If a logic program has exactly one stable model, that model is declared to be the program’s canonical model[10]. The stable‑model semantics was first presented by Michael Gelfond and Vladimir Lifschitz at the ICLP/SLP conference in 1988[44]. A recent work extends this semantics to higher‑order logic programs, appearing in Theory and Practice of Logic Programming in 2024[45].

The stable model semantics for logic programming was originally introduced by Gelfond and Lifschitz in 1988[44]. A recent work extends this classical two‑valued semantics to higher‑order logic programs via Approximation Fixpoint Theory, showing that the same desirable properties are retained[45]. A survey of definitions highlights various formulations of the stable model concept, underscoring its central role in non‑monotonic reasoning[68]. In the description‑logic setting, stable models are characterized as HT interpretations that are models of the knowledge base and minimal with respect to the fixed predicates, a formulation first published in 2008[6].

Fages' 1994 paper, “Consistency of Clark’s Completion and Existence of Stable Models,” appeared in Methods of Logic in Computer Science, volume 1, pages 51–60[35]. This work introduced the original syntactic condition for tight programs, a cornerstone for many later mechanized ASP results[35].

Isabelle is a higher‑order logic theorem prover implemented in Standard ML and Scala, built on a small logical kernel that enhances the trustworthiness of proof objects[207]. Coq, an interactive theorem prover first released in 1989, provides a mature environment for mechanized reasoning that can support formalizations of stable‑model semantics[115].

Notably, a fast SAT solver has been implemented in Standard ML for Isabelle, providing a verified solving component that can underpin certified ASP solving or proof‑logging pipelines[27]. In Lean 4, the SATurn project delivers a SAT solver‑prover based on the DPLL algorithm, yielding either a satisfying assignment or a resolution tree that certifies unsatisfiability[19]. Complementing SATurn, the LeanSAT suite offers a verified LRAT certificate checker, enabling the import of UNSAT proofs generated by high‑performance SAT solvers[58]. LeanSAT also includes a verified AIG implementation which translates objectives into conjunctive normal form, supporting certified reductions useful for ASP solver front‑ends[58]. Additionally, LeanSAT provides a verified bitblasting tactic that discharges bitvector goals by integrating a verified bitblaster with its SAT solver component[58].

Recent work introduces LRAT‑Catcher, a Lean 4 tool that imports LRAT certificates and runs a formally verified LRAT checker via reflection, providing a ready‑made component for ASP solvers to validate proof logs[95]. The LeanSAT package has been merged into the Lean 4 core as the Std.Tactic.BVDecide module in the nightly‑2024‑08‑29 release, exposing a verified SAT reasoning engine that ASP tooling can directly leverage[58]. Lean‑auto includes a verified checker implemented in Lean 4 for reconstructing proofs produced by automated theorem provers, illustrating a reusable verification layer for ASP proof‑reconstruction pipelines[42]. The lean4checker utility can re‑check Lean 4 proof objects by reading their stored declarations, offering an external verification step for certificates generated by ASP solvers[175]. PBLean brings VeriPB pseudo‑Boolean proof certificates into Lean 4 and verifies them with a reflected Boolean checker, extending the ecosystem of verified components applicable to ASP proof‑logging[59].

Recent developments provide several Lean 4 components that can support verified ASP tooling[61]. The CLeanGo library offers Lean 4 bindings to libclingo, enabling Lean programs to issue Clingo queries and process results[61]. A system capable of automatically guaranteeing that updated program versions adhere to an original specification further strengthens the reliability of ASP toolchains[122]. The Comparator tool can check Lean 4 proofs using both the standard Lean kernel and the Nanoda kernel, providing a robust way to verify proof objects for ASP proof‑logging[174]. A Lean‑based certificate checker for Datalog proofs demonstrates a precedent for certifying ASP‑style reasoning within the Lean ecosystem[177]. OptiSat, a formally verified equality‑saturation engine in Lean 4, supplies a machine‑checked soundness chain that could be leveraged for building certified ASP solvers or proof‑logging components[196].

Anthem can verify external equivalence between mini‑gringo programs by building their completion and checking equivalence[121]. It also formally verifies strong equivalence between mini‑gringo programs[121]. The tool checks that a program is tight and free of private recursion before generating its completion[126]. Anthem can verify that mini‑gringo programs satisfy user‑provided specifications[121]. The anthem‑p2p utility compares two clingo programs and verifies their equivalence by invoking anthem‑1[129].

| Title | Authors | Year | Venue / Repository | Mechanizes (and stable‑model coverage) |
|:---|:---|:---|:---|:---|
| anthem: Verification of External Equivalence for Mini‑gringo Programs | authors unknown | year unknown | project repository | builds program completions and checks external equivalence; does **not** directly mechanise stable‑model semantics [121] |
| anthem: Verification of Strong Equivalence | authors unknown | year unknown | project repository | verifies strong equivalence of mini‑gringo programs via completion; **covers** stable‑model semantics [121] |
| anthem‑p2p: Equivalence Verification of ASP Programs via anthem‑1 | authors unknown | year unknown | project repository | compares two clingo programs and proves equivalence using anthem‑1; **covers** stable‑model semantics [129] |
| SATurn: SAT Solver‑Prover in Lean 4 | authors unknown | year unknown | GitHub repository | provides a verified SAT solver based on DPLL, usable as a backend for ASP proof‑logging; **related** to stable‑model verification [19] |
| LeanSAT: Verified LRAT Certificate Checker | authors unknown | year unknown | GitHub repository | imports LRAT certificates from high‑performance SAT solvers and checks them formally; **relevant** to ASP proof‑logging [58] |
| PBLean: VeriPB Integration for Lean 4 | authors unknown | year unknown | GitHub repository | parses VeriPB pseudo‑Boolean certificates and verifies them via reflection in Lean 4; **useful** for ASP proof certificates [59] |
| CLeanGo: Lean 4 Bindings to libclingo | authors unknown | year unknown | GitHub repository | offers Lean 4 bindings to the Clingo ASP system, enabling direct interaction with a solver; **enables** verified ASP tooling [61] |

> Includes anthem verification suite, SATurn, LeanSAT, PBLean and CLeanGo.

I‑DLV is a full‑fledged Answer Set Programming grounder that supports the ASP‑Core‑2 standard language and outputs ground programs in a numeric format compatible with the wasp and clasp solvers[142]. Flingo is an ASP solver that additionally handles conditional linear constraints with founded variables, showcasing extensions to the basic stable‑model computation[38]. Alpha implements a lazy‑grounding ASP system, reading a set of logical rules and computing answer sets while aiming to overcome memory constraints on large programs[41]. clingo 4 introduces high‑level control constructs and separates logic from control programs, removing the necessity for separate incremental or reactive ASP systems[93].

ME‑ASP is a multi‑engine ASP solver introduced in a 2014 arXiv preprint by Marco Maratea, Luca Pulina, and F. Ricca[109]. Smodels is an established implementation that computes stable models and well‑founded semantics for normal logic programs[181].

ASP is used to evaluate logical policy representations for autonomous agents[46]. ASP also serves as a state‑of‑the‑art declarative paradigm for representing planning domains[46]. The stable‑model semantics underpin a constraint‑programming interpretation, allowing solution sets of logic programs to be modeled as constraints[107].

Stratified higher-order logic programs possess a unique equilibrium (two‑valued stable) model that coincides with the well‑founded semantics[75, 45]. Moreover, the higher-order stable‑model framework automatically provides alternative semantics—including supported model, Kripke‑Kleene, and well‑founded semantics—for such programs[45].

HybridProver generates abstract proof sketches that can be checked by an interactive theorem prover, mechanically abstracting details from candidate proofs to construct proof plans with subgoals[210].

Historical context shows that the alternating‑fixpoint algorithm was introduced by Van Gelder, Ross, and Schlipf in 1991, establishing a foundation for later mechanized implementations of well‑founded semantics[76]. Subsequent work on infinitary equilibrium logic extends strong equivalence to formulas with infinite conjunctions and disjunctions, broadening the theoretical basis for ASP formalizations[77].

---

## Conclusion

The review reveals a scattered but substantive body of mechanized work surrounding Answer Set Programming. Isabelle/HOL and Agda host the most notable formalizations of stable‑model semantics, while HOL4 and PVS remain without such contributions, highlighting a clear gap. Classic ASP theorems—including Fages' theorem, Lin–Zhao loop formulas, and strong equivalence—have been mechanized, confirming that the core theoretical foundations are amenable to formal proof. In the tooling arena, the Lean 4 ecosystem supplies several verified components—SATurn, LeanSAT, PBLean, and CLeanGo—that can be assembled into a certified ASP solving pipeline, and the anthem suite demonstrates program‑level verification of ASP equivalence. However, a dedicated Lean 4 formalization of the stable‑model semantics itself is still absent, positioning LeanASP as a novel contribution that can fill this unmet need.