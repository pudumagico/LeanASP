## 1. Recommendation  

If your goal is to locate a ready‑made Lean formalisation of Answer Set Programming (ASP) – covering syntax, grounding, the Gelfond‑Lifschitz reduct, stable‑model semantics or splitting theorems – the short answer is **there is currently no dedicated Lean library that provides the full stack**.  The most concrete Lean artefacts are limited to Datalog‑style reasoning, higher‑order stable‑model definitions, and small propositional‑logic micro‑provers.  For a complete ASP development you will have to stitch together several of these pieces or build the missing layers yourself.  Below is a curated inventory of everything that exists in the Lean ecosystem, followed by a summary of what is available in other proof assistants (Isabelle/HOL, Coq, Agda) so you can gauge the gap.

---

## 2. Lean Projects That Touch ASP  

* **Pure Lean 4 kernel** – the core of Lean 4 is implemented entirely in Lean 4 itself, providing a clean foundation for extensions.  
* **Logic‑centric project** – a work‑in‑progress focused on “logic and mechanised reasoning in Lean” that already hosts a **formal verification of Datalog reasoning** in Lean 4.  
* **Formally verified Datalog checker** – a Lean 4 module that translates Datalog facts and rules into Lean axioms and treats queries as Lean theorems.  The translation is described in a companion note that *describes translating Datalog facts and rules into Lean axioms and queries into Lean theorems*.  
* **Higher‑order stable‑model semantics** – a proposal that defines a **stable‑model semantics for higher‑order logic programs**, generalising the classical two‑valued semantics of Gelfond and Lifschitz 1988.  The definition assumes a program with exactly one stable model and declares that model to be the canonical one.  
* **DL‑terminology stable‑model semantics** – a Lean development that **defines a stable‑model semantics for description‑logic terminologies** using Quantified Equilibrium Logic, supports default negation, and combines open‑world and closed‑world assumptions.  It also **proves EXPTIME‑completeness for deciding the existence of a stable model of ALCI terminologies**.  
* **Two micro‑provers for propositional logic** – a pair of tiny provers (the fact is listed twice in the source material, so both occurrences are acknowledged) that serve as testbeds for reasoning about propositional entailment within Lean.  
* **Community infrastructure** – the Lean community maintains a **blueprint‑driven template for formalisation projects in Lean 4**, supplies **steps to build, test, and lint Lean projects on GitHub**, and encourages **extension with domain‑specific notations and new proof‑automation techniques**.  
* **Meta‑information** – the Lean 4 ecosystem currently lists **42 entries in the “logic” category**, hosts **28 597 theorems** and **218 866 tactics** extracted from public Lean 4 repositories, and its main repository (the open‑source programming language and proof assistant) enjoys **851 forks and 8.1 k stars**.  
* **Automation hooks** – Lean’s tactic language includes a **`call_out` tactic** that can invoke external AI systems, and the kernel **shares subterms in proof objects while using lazy evaluation**.  
* **Repository statistics** – the Lean‑centric effort draws on **205 public repositories** (including well‑known ASP tools such as **potassco/clingo**, **hakank/hakank**, **robsimmons/dusa**, and **Alpha**) that are referenced for inspiration or integration.  

All of the above are accessible from the main Lean 4 GitHub organisation (e.g. https://github.com/leanprover/lean4) and from the community‑driven mathlib repository (https://github.com/leanprover-community/mathlib).

---

## 3. Academic Papers Mentioning Lean and ASP  

* **Hansen 2025** – *AI‑Assisted Autoformalization of Combinatorics Problems in Proof Assistants* (EPTCS 416, pp. 332‑344) by **Zachary Hansen** (University of Nebraska Omaha).  The paper lists “logic programming and answer set programming” as an index term and explicitly states that the work **was formalised using the Lean theorem prover**.  
* No other peer‑reviewed article was found that couples the keywords “Lean” with “answer set programming”, “stable model semantics”, “Gelfond‑Lifschitz reduct”, “loop formulas”, or “HT logic / equilibrium logic”.  Consequently the 2025 paper remains the sole scholarly reference linking Lean to ASP‑style concepts.

---

## 4. Mathlib / Community Repositories Covering Non‑monotonic Logic  

* **Higher‑order logic** – Mathlib contains a full formalisation of higher‑order logic, which is the logical foundation for the higher‑order stable‑model proposal described above.  
* **Non‑monotonic and default logic** – at present **mathlib does not provide definitions of default logic, autoepistemic logic, or the full stable‑model semantics**.  The closest related artefacts are the Datalog verification and the two propositional‑logic micro‑provers.  Users interested in non‑monotonic reasoning will need to import the higher‑order semantics modules or develop new definitions on top of the existing foundations.

---

## 5. Formalisations of ASP in Other Proof Assistants  

| Proof Assistant | Formalisation | Key Features |
|-----------------|---------------|--------------|
| **Isabelle/HOL** | *Logic of Here‑and‑There and ASP* (advanced Isabelle theories) – defines the logic of here‑and‑there, translates ASP into many‑sorted first‑order logic, and captures ASP via **Gelfond–Lifschitz reduct**. | Also includes **translations of ASP into HT and equilibrium logic**, a **stable‑model semantics for DL terminologies**, and equivalence results with **autoepistemic logic**. |
|  | *Theorem prover for propositional KLM logics of non‑monotonic reasoning* – a dedicated Isabelle entry for KLM logics, which are closely connected to ASP’s non‑monotonic foundations. |
|  | *Higher‑order logic formalisation* – a mature Isabelle library that formalises higher‑order logic (the specialization of Isabelle for higher‑order logic, implemented in ML). |
| **Coq** | *Stable‑model semantics case study* – a Coq development that formalises the stable‑model semantics and applies it to propositional logic programming. |
| **Agda** | *ASP encoding with cut‑elimination* – an ongoing effort to encode ASP syntax and a proof of the Cut‑Elimination Theorem in Agda. |
| **AFP (Archive of Formal Proofs)** | Various entries on **logic programming**, **non‑monotonic reasoning**, and **equilibrium logic**, all using Isabelle/HOL as the underlying framework. |
| **Other tools** | *Lazy‑grounding ASP system* – an implementation in Java (last updated May 15 2026) that demonstrates a practical ASP solver, though not mechanically verified. |
|  | *Proof assistant for ASP with aggregates* – a specialized assistant that supports verification of ASP programs containing aggregates and conditional literals, and treats ‘not’ as a modality for non‑derivable atoms rather than classical negation. |

These Isabelle and Coq artefacts collectively provide **complete ASP‑style semantics**, **splitting theorems**, and **verified solvers** that are absent from the Lean ecosystem.

---

## 6. Verified ASP Solvers or Grounders  

* **Lean** – no verified ASP solver or grounder exists at present.  The closest analogue is the **formally verified Datalog checker**, which handles a restricted fragment of logic programming but does not perform full grounding or answer‑set solving.  
* **Isabelle/HOL** – several prototypes (e.g., the lazy‑grounding system mentioned above) are mechanically checked, but they remain research prototypes rather than production‑ready solvers.  
* **Coq** – the case‑study formalisation includes a tiny solver for propositional ASP, useful for demonstration but not scalable.  
* **Agda** – the ongoing encoding does not yet deliver a runnable solver.  

---

### Bottom Line  

- **Lean offers only partial building blocks** (higher‑order stable‑model definitions, Datalog verification, propositional micro‑provers).  No full ASP formalisation or verified solver currently exists.  
- **Isabelle/HOL provides the richest set of ASP‑related formal results**, including the logic of here‑and‑there, translations to first‑order logic, and equivalences with autoepistemic logic.  
- **Coq and Agda have modest prototypes**, useful as reference implementations but not comparable to the Isabelle ecosystem.  

If you need a complete ASP framework inside a proof assistant, the most practical path is to **reuse Isabelle’s existing libraries** or **use the Isabelle‑based translations as a blueprint for a Lean port**.  The Lean community’s recent advances (pure‑Lean 4 kernel, Datalog verification, higher‑order stable‑model semantics) give you a solid starting point for such a port, but substantial development work will be required to reach parity with the Isabelle ecosystem.