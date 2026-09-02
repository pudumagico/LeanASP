import LeanASP.Core
import LeanASP.Theorems

/-!
# ASP examples

Each example is a small program over `String` atoms (atoms are printed
verbatim, which keeps `#eval` output readable). Every example is checked
with `#guard` at elaboration time, so `lake build` is the test suite.

Constructs covered:

1. Facts.
2. Positive Horn rules.
3. Negation as failure.
4. Negation as failure with overriding exception.
5. Even loop (choice → two stable models).
6. Odd loop (no stable model).
7. Constraints (encoded with a `bot ← body, not bot` sink).
8. Default reasoning à la Reiter (`ab/1` abnormality).
9. Transitive closure / reachability.
10. 2-colouring a small graph.
11. Schur-style choice over an explicit domain.
12. Supportedness check: a self-supporting cycle is *not* a stable model.
-/

open LeanASP

namespace LeanASP.Examples

/-- Build a fact `a.` -/
def fact (a : String) : Rule String := { head := a }

/-- Build `a ← b₁, …, bₘ.` -/
def horn (a : String) (body : List String) : Rule String :=
  { head := a, pos := body }

/-- Build `a ← p₁,…, not n₁,…`. -/
def rule (a : String) (pos neg : List String) : Rule String :=
  { head := a, pos := pos, neg := neg }

/-- Compare two answer-set lists as multisets-of-sets (order-independent). -/
def sameModels (xs ys : List (Interp String)) : Bool :=
  xs.length = ys.length
    && xs.all (fun x => ys.any (Interp.equiv x))
    && ys.all (fun y => xs.any (Interp.equiv y))

-- ──────────────────────────────────────────────────────────────────────────
-- 1. Facts only.
-- ──────────────────────────────────────────────────────────────────────────

/-- `bird.  penguin.`  →  single stable model `{bird, penguin}`. -/
def ex1_facts : Program String :=
  [ fact "bird", fact "penguin" ]

#eval ex1_facts.stableModels
#guard sameModels ex1_facts.stableModels [["bird", "penguin"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 2. Positive Horn rule.
-- ──────────────────────────────────────────────────────────────────────────

/-- `bird.  flies ← bird.` -/
def ex2_horn : Program String :=
  [ fact "bird", horn "flies" ["bird"] ]

#eval ex2_horn.stableModels
#guard sameModels ex2_horn.stableModels [["bird", "flies"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 3. Negation as failure.
-- ──────────────────────────────────────────────────────────────────────────

/-- `bird.  flies ← bird, not penguin.`  →  `{bird, flies}`. -/
def ex3_naf : Program String :=
  [ fact "bird", rule "flies" ["bird"] ["penguin"] ]

#eval ex3_naf.stableModels
#guard sameModels ex3_naf.stableModels [["bird", "flies"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 4. NAF with overriding exception (Tweety the penguin).
-- ──────────────────────────────────────────────────────────────────────────

/-- Adding `penguin.` blocks the default. -/
def ex4_tweety : Program String :=
  [ fact "bird", fact "penguin", rule "flies" ["bird"] ["penguin"] ]

#eval ex4_tweety.stableModels
#guard sameModels ex4_tweety.stableModels [["bird", "penguin"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 5. Even loop / choice.
-- ──────────────────────────────────────────────────────────────────────────

/-- `p ← not q.  q ← not p.`  → two stable models `{p}` and `{q}`. -/
def ex5_choice : Program String :=
  [ rule "p" [] ["q"], rule "q" [] ["p"] ]

#eval ex5_choice.stableModels
#guard sameModels ex5_choice.stableModels [["p"], ["q"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 6. Odd loop — no stable model.
-- ──────────────────────────────────────────────────────────────────────────

/-- `p ← not p.` is inconsistent under stable-model semantics. -/
def ex6_odd : Program String :=
  [ rule "p" [] ["p"] ]

#eval ex6_odd.stableModels
#guard ex6_odd.stableModels = []

-- ──────────────────────────────────────────────────────────────────────────
-- 7. Constraint via "bot ← body, not bot".
-- ──────────────────────────────────────────────────────────────────────────

/--
Choice `p ← not q.  q ← not p.` plus the constraint `:- p.` (forbid `p`).
Encoded as `bot ← p, not bot.`  Expected stable models: just `{q}`.
-/
def ex7_constraint : Program String :=
  [ rule "p" [] ["q"]
  , rule "q" [] ["p"]
  , rule "bot" ["p"] ["bot"] ]

#eval ex7_constraint.stableModels
#guard sameModels ex7_constraint.stableModels [["q"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 8. Default reasoning with an abnormality predicate.
-- ──────────────────────────────────────────────────────────────────────────

/--
`bird.  ab.  flies ← bird, not ab.`  Setting `ab` blocks `flies`.
`{bird, ab}` should be the unique stable model.
-/
def ex8_abnormality : Program String :=
  [ fact "bird", fact "ab", rule "flies" ["bird"] ["ab"] ]

#eval ex8_abnormality.stableModels
#guard sameModels ex8_abnormality.stableModels [["bird", "ab"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 9. Transitive closure / reachability.
-- ──────────────────────────────────────────────────────────────────────────

/--
Edges  a→b, b→c, c→d.  Reachability from `a` via
  `reach_a.`  and  `reach_X ← reach_Y, edge_YX.`
Expected stable model: `{reach_a, reach_b, reach_c, reach_d, edge_ab, edge_bc, edge_cd}`.
-/
def ex9_reach : Program String :=
  [ fact "edge_ab", fact "edge_bc", fact "edge_cd"
  , fact "reach_a"
  , horn "reach_b" ["reach_a", "edge_ab"]
  , horn "reach_c" ["reach_b", "edge_bc"]
  , horn "reach_d" ["reach_c", "edge_cd"] ]

#eval ex9_reach.stableModels
#guard ex9_reach.stableModels.length = 1
#guard ex9_reach.stableModels.head!.contains "reach_d"

-- ──────────────────────────────────────────────────────────────────────────
-- 10. 2-colouring the path a — b — c.
-- ──────────────────────────────────────────────────────────────────────────

/--
Choice rules pick a colour per node; a `bot ← red_X, red_Y, not bot` rule
forbids two adjacent nodes from sharing a colour. Edges: a–b and b–c.
Expected: two stable models, one with `b` red and one with `b` blue.
-/
def ex10_color : Program String :=
  [ -- choices
    rule "red_a"  [] ["blue_a"], rule "blue_a" [] ["red_a"]
  , rule "red_b"  [] ["blue_b"], rule "blue_b" [] ["red_b"]
  , rule "red_c"  [] ["blue_c"], rule "blue_c" [] ["red_c"]
    -- constraints: no edge may share a colour
  , rule "bot" ["red_a",  "red_b"]  ["bot"]
  , rule "bot" ["blue_a", "blue_b"] ["bot"]
  , rule "bot" ["red_b",  "red_c"]  ["bot"]
  , rule "bot" ["blue_b", "blue_c"] ["bot"] ]

#eval ex10_color.stableModels
#guard ex10_color.stableModels.length = 2

-- ──────────────────────────────────────────────────────────────────────────
-- 11. Schur-style: pick one element from {x₁, x₂, x₃}, no further choice.
-- ──────────────────────────────────────────────────────────────────────────

/--
Three mutually-exclusive choice rules:
  `x1 ← not x2, not x3.   x2 ← not x1, not x3.   x3 ← not x1, not x2.`
Each makes itself true precisely when the others are false. Three stable
models: `{x1}`, `{x2}`, `{x3}`.
-/
def ex11_pick_one : Program String :=
  [ rule "x1" [] ["x2", "x3"]
  , rule "x2" [] ["x1", "x3"]
  , rule "x3" [] ["x1", "x2"] ]

#eval ex11_pick_one.stableModels
#guard sameModels ex11_pick_one.stableModels [["x1"], ["x2"], ["x3"]]

-- ──────────────────────────────────────────────────────────────────────────
-- 12. Supportedness: an unsupported cycle is *not* a stable model.
-- ──────────────────────────────────────────────────────────────────────────

/--
`p ← q.  q ← p.`  `{p, q}` is a classical model but neither atom has a
non-circular derivation, so the only stable model is `∅`.
-/
def ex12_support : Program String :=
  [ horn "p" ["q"], horn "q" ["p"] ]

#eval ex12_support.stableModels
#guard sameModels ex12_support.stableModels [[]]

-- ──────────────────────────────────────────────────────────────────────────
-- Theorems applied to the examples
-- ──────────────────────────────────────────────────────────────────────────

/-- `decide` discharges any concrete `IsStableModel`/`Models` claim. -/
example : IsStableModel ex5_choice ["p"]            := by decide
example : IsStableModel ex5_choice ["q"]            := by decide
example : ¬ IsStableModel ex5_choice ["p", "q"]     := by decide
example : ¬ IsStableModel ex5_choice []             := by decide
example : IsStableModel ex8_abnormality ["bird", "ab"] := by decide

/-- The general soundness theorem instantiated for one of the example programs. -/
example (I : Interp String) (h : IsStableModel ex5_choice I) :
    Models ex5_choice I :=
  stable_implies_models h

/-- For *any* program, every enumerated answer set is stable. -/
example (P : Program String) :
    ∀ I ∈ P.stableModels, IsStableModel P I :=
  stableModels_sound P

/-- The reduct is positive — used by the minimality proof. -/
example (P : Program String) (I : Interp String) :
    (reduct P I).isPositive :=
  reduct_isPositive P I

/-- Every atom of a stable model is one of the program's atoms (supportedness). -/
example (P : Program String) (I : Interp String) (h : IsStableModel P I) :
    ∀ x ∈ I, x ∈ P.atoms :=
  stable_supported h

end LeanASP.Examples
