import LeanASP.Clingo
import LeanASP.Alternating

/-!
# Competition-style benchmarks, at miniature scale

ASP Competition problems are stated as an *encoding* with variables plus an
*instance* of ground facts. `Benchmark` keeps that split, and
`Benchmark.program` grounds the pair into the `Program GroundAtom` the
propositional layer already solves.

The instances are tiny, and deliberately so. `Program.stableModelsWF` searches
`2^{|wfOpen|}` candidates at roughly 10⁴ per second, which puts the ceiling near
twenty undecided atoms; a real competition instance grounds to 10⁴–10⁷. So these
benchmarks test the *semantics* against `clingo` on real encodings, not the
search on real instances. `scripts/crosscheck.sh` reports `|wfOpen|` for each
one and skips any that exceeds its budget, so adding an oversized instance
degrades to a `clingo`-only report rather than hanging the suite.

Five domains, all inside the fragment this development covers (no arithmetic,
no intervals, no function symbols, no aggregates, one head atom per rule):

* `colour` — graph 3-colouring.
* `indset` — independent sets.
* `reach` — reachability; stratified, so the window closes to nothing.
* `ham` — Hamiltonian cycle; not tight, so loop formulas are what justify it.
* `sat` — 3-SAT as a guess-and-check program.
-/

namespace LeanASP.Benchmarks

open LeanASP

/-! ## The benchmark record. -/

/-- An encoding with variables, an instance of ground facts, and the domain
    each variable ranges over. -/
structure Benchmark where
  name : String
  encoding : FOProgram
  facts : FOProgram
  domain : String → List String

/-- The ground program the solver actually sees. -/
def Benchmark.program (b : Benchmark) : Program GroundAtom :=
  (b.encoding ++ b.facts).ground b.domain

/-- `p(c₁, …).` -/
def fact (p : String) (args : List String) : FORule := { head := at1 p (args.map con) }

/-- `⊥ ← pos, not neg`, in the `bot ← body, not bot` encoding `Clingo` prints
    back as `:- body.` -/
def cnstr (pos neg : List FOAtom) : FORule :=
  { head := at1 "bot" [], pos := pos, neg := neg ++ [at1 "bot" []] }

/-! ## Instances. -/

/-- Nodes and directed edges. -/
abbrev Graph := List String × List (String × String)

def graphFacts (g : Graph) : FOProgram :=
  g.1.map (fun n => fact "node" [n]) ++ g.2.map fun e => fact "edge" [e.1, e.2]

/-- `neq(x,y)` for every ordered pair of distinct nodes. This fragment has no
    built-in comparison, so inequality is supplied as data. -/
def neqFacts (ns : List String) : FOProgram :=
  ns.flatMap fun x => (ns.filter (· != x)).map fun y => fact "neq" [x, y]

def cycle4 : Graph := (["1", "2", "3", "4"], [("1", "2"), ("2", "3"), ("3", "4"), ("4", "1")])

def path4 : Graph := (["a", "b", "c", "d"], [("a", "b"), ("b", "c"), ("c", "d")])

/-- A triangle with one edge reversed. The reversal makes the 2-cycle
    `1 → 2 → 1` pass both degree bounds, so it is the reachability constraint
    that has to reject it. -/
def revTri : Graph := (["1", "2", "3"], [("1", "2"), ("2", "3"), ("3", "1"), ("2", "1")])

/-- The 4-cycle with one chord: exactly one Hamiltonian cycle, and a window
    above the default budget, so the suite reports it from `clingo` alone
    unless the budget is raised. -/
def chord4 : Graph :=
  (["1", "2", "3", "4"], [("1", "2"), ("2", "3"), ("3", "4"), ("4", "1"), ("2", "4")])

/-! ## Graph colouring.

One of three colours per node, by mutual negation; adjacent nodes differ. -/

def colours : List String := ["r", "g", "b"]

def colourEnc : FOProgram :=
  colours.map (fun c =>
    { head := at1 "col" [v "X", con c]
    , pos := [at1 "node" [v "X"]]
    , neg := (colours.filter (· != c)).map fun d => at1 "col" [v "X", con d] }) ++
  [cnstr [at1 "edge" [v "X", v "Y"], at1 "col" [v "X", v "C"], at1 "col" [v "Y", v "C"]] []]

/-- Many-sorted: `C` ranges over colours, everything else over nodes. -/
def colourBench (name : String) (g : Graph) : Benchmark :=
  { name, encoding := colourEnc, facts := graphFacts g
  , domain := fun x => if x = "C" then colours else g.1 }

/-! ## Independent sets.

Each node is in or out; no edge joins two chosen nodes. -/

def indsetEnc : FOProgram :=
  [ { head := at1 "in" [v "X"], pos := [at1 "node" [v "X"]], neg := [at1 "out" [v "X"]] }
  , { head := at1 "out" [v "X"], pos := [at1 "node" [v "X"]], neg := [at1 "in" [v "X"]] }
  , cnstr [at1 "edge" [v "X", v "Y"], at1 "in" [v "X"], at1 "in" [v "Y"]] [] ]

def indsetBench (name : String) (g : Graph) : Benchmark :=
  { name, encoding := indsetEnc, facts := graphFacts g, domain := fun _ => g.1 }

/-! ## Reachability.

Negation-free, so the well-founded model decides every atom and the window
closes to nothing: one answer set, found without any search. -/

def reachEnc (start : String) : FOProgram :=
  [ { head := at1 "r" [con start] }
  , { head := at1 "r" [v "Y"], pos := [at1 "r" [v "X"], at1 "edge" [v "X", v "Y"]] } ]

def reachBench (name : String) (g : Graph) (start : String) : Benchmark :=
  { name, encoding := reachEnc start, facts := graphFacts g, domain := fun _ => g.1 }

/-! ## Hamiltonian cycle.

Choose edges, bound both degrees by one, and require every node reachable from
`start` along the chosen edges. The reachability rules recur through `in`, so
the program is *not* tight: this is the benchmark where supportedness is not
enough and the loop formulas of `Dependency` earn their place. -/

def hamEnc (start : String) : FOProgram :=
  [ { head := at1 "in" [v "X", v "Y"], pos := [at1 "edge" [v "X", v "Y"]]
    , neg := [at1 "out" [v "X", v "Y"]] }
  , { head := at1 "out" [v "X", v "Y"], pos := [at1 "edge" [v "X", v "Y"]]
    , neg := [at1 "in" [v "X", v "Y"]] }
  , cnstr [at1 "in" [v "X", v "Y"], at1 "in" [v "X", v "Z"], at1 "neq" [v "Y", v "Z"]] []
  , cnstr [at1 "in" [v "X", v "Z"], at1 "in" [v "Y", v "Z"], at1 "neq" [v "X", v "Y"]] []
  , { head := at1 "r" [v "Y"], pos := [at1 "in" [con start, v "Y"]] }
  , { head := at1 "r" [v "Y"], pos := [at1 "r" [v "X"], at1 "in" [v "X", v "Y"]] }
  , cnstr [at1 "node" [v "X"]] [at1 "r" [v "X"]] ]

def hamBench (name : String) (g : Graph) (start : String) : Benchmark :=
  { name, encoding := hamEnc start, facts := graphFacts g ++ neqFacts g.1
  , domain := fun _ => g.1 }

/-! ## 3-SAT.

Guess a truth value per variable, derive which clauses are satisfied, and rule
out any clause that is not. -/

/-- A clause as its positive and its negative variables. -/
abbrev Clause := List String × List String

def satEnc : FOProgram :=
  [ { head := at1 "t" [v "V"], pos := [at1 "var" [v "V"]], neg := [at1 "f" [v "V"]] }
  , { head := at1 "f" [v "V"], pos := [at1 "var" [v "V"]], neg := [at1 "t" [v "V"]] }
  , { head := at1 "sat" [v "C"], pos := [at1 "poslit" [v "C", v "V"], at1 "t" [v "V"]] }
  , { head := at1 "sat" [v "C"], pos := [at1 "neglit" [v "C", v "V"], at1 "f" [v "V"]] }
  , cnstr [at1 "clause" [v "C"]] [at1 "sat" [v "C"]] ]

def clauseIds (n : Nat) : List String := (List.range n).map fun i => s!"c{i}"

def satFacts (vars : List String) (cs : List Clause) : FOProgram :=
  vars.map (fun x => fact "var" [x]) ++
  ((clauseIds cs.length).zip cs).flatMap fun (cid, c) =>
    fact "clause" [cid] :: (c.1.map fun x => fact "poslit" [cid, x]) ++
      c.2.map fun x => fact "neglit" [cid, x]

def satBench (name : String) (vars : List String) (cs : List Clause) : Benchmark :=
  { name, encoding := satEnc, facts := satFacts vars cs
  , domain := fun x => if x = "C" then clauseIds cs.length else vars }

/-- `(x ∨ y ∨ ¬z) ∧ (z ∨ ¬x) ∧ (¬x ∨ ¬y)`. -/
def sat3Instance : List Clause := [(["x", "y"], ["z"]), (["z"], ["x"]), ([], ["x", "y"])]

/-! ## The suite.

Instance sizes are chosen so that `|wfOpen|` stays in the low teens; the
budget in `scripts/crosscheck.sh` (default 14) is what enforces it. The window
is `3·|V|`, `2·|V|`, `2·|E| + |V|` and `2·|vars| + |clauses|` respectively,
plus one for the sink atom `bot`, which is a head like any other and so is
searched too. `reach` has no constraint and no negation, so its window is
empty, and `ham-chord4` sits one over the default budget on purpose: it is
what the skip path looks like when it fires. -/

def benchmarks : List Benchmark :=
  [ colourBench "colour-c4" cycle4
  , colourBench "colour-p4" path4
  , indsetBench "indset-c4" cycle4
  , reachBench "reach-p4" path4 "a"
  , hamBench "ham-tri" revTri "1"
  , hamBench "ham-chord4" chord4 "1"
  , satBench "sat3" ["x", "y", "z"] sat3Instance ]

/-! ## Cheap checks.

Safety and window size only. The enumerations themselves belong to
`scripts/crosscheck.sh`, where they are compared with `clingo` rather than
merely counted. -/

example : ∀ b ∈ benchmarks, ∀ r ∈ b.encoding, r.safe := by decide

#guard (benchmarks.map fun b => b.program.wfOpen.length) == [13, 13, 9, 0, 12, 15, 10]

-- Stratified: the well-founded model settles reachability outright.
#guard (reachBench "reach-p4" path4 "a").program.stableModelsWF.length == 1

end LeanASP.Benchmarks
