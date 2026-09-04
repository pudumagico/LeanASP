import LeanASP.Clingo
import LeanASP.Certificate

/-!
# Puzzles

Three standard ASP benchmarks, written with the library's own combinators and
checked against the semantics. The programs are generated rather than typed
out, which is how one writes them in practice and keeps them readable.

A note on cost. `Program.stableModelsFast` searches `2^{|open heads|}`
candidates; with sixteen cells that is 65 536 candidates, each one a reduct
plus a fixpoint. That is fine for the 4-cycle colouring but not for a build
step, so for the larger puzzles we check *given* interpretations —
`IsStableModelFast` on one candidate is cheap — and leave the counting to
`clingo` via `Program.toClingo` (`scripts/crosscheck.sh`).

`clingo` reports 2 answer sets for `queens4`, 1 for `hamiltonian` and 23 for
`blocks`, and the answer sets it prints for the first two are exactly
`queensSolution` and `hamPath` below.

* `queens4` — 4-queens, one queen per row by mutual negation.
* `hamiltonian` — a Hamiltonian path in a small DAG, with reachability.
* `blocks` — a two-step blocks-world plan with inertia.
-/

set_option maxRecDepth 100000

namespace LeanASP.Puzzles

open LeanASP

/-- A constraint `⊥ ← body`, in the `bot ← body, not bot` encoding. -/
def constraint (body : List String) : Rule String :=
  { head := "bot", pos := body, neg := ["bot"] }

/-! ## 4-queens.

Exactly one queen per row: `q(i,j)` holds when no other cell of row `i` does.
The constraints forbid two queens on a column or a diagonal. -/

def rows : List Nat := [0, 1, 2, 3]

def cells : List (Nat × Nat) := rows.flatMap fun i => rows.map fun j => (i, j)

def qa (i j : Nat) : String := s!"q({i},{j})"

/-- Two cells attack each other (same column or same diagonal). -/
def attacks (c d : Nat × Nat) : Bool :=
  (c.1 != d.1 || c.2 != d.2) &&
    (c.2 == d.2 || c.1 + d.2 == d.1 + c.2 || c.1 + c.2 == d.1 + d.2)

def queens4 : Program String :=
  (cells.map fun c =>
      { head := qa c.1 c.2, neg := (rows.filter (· != c.2)).map (qa c.1) }) ++
  (cells.flatMap fun c => (cells.filter (attacks c)).map fun d =>
      constraint [qa c.1 c.2, qa d.1 d.2])

/-- `. Q . .` / `. . . Q` / `Q . . .` / `. . Q .` is one of the two solutions. -/
def queensSolution : List String := [qa 0 1, qa 1 3, qa 2 0, qa 3 2]

#guard IsStableModelFast queens4 queensSolution
#guard !IsStableModelFast queens4 [qa 0 0, qa 1 1, qa 2 2, qa 3 3]
#guard !IsStableModelFast queens4 [qa 0 1, qa 1 3, qa 2 0]

/-- The solution comes with a derivation certificate. -/
example : IsStableModel queens4 queensSolution := by asp_check

/-! ## Hamiltonian path.

The DAG `1 → 2 → 3 → 4`, `1 → 3`, `2 → 4`. Edges are chosen or not; the
chosen edges must have out- and in-degree at most one, and every node must be
reachable from `1` along them. -/

def hnodes : List Nat := [1, 2, 3, 4]

def hedges : List (Nat × Nat) := [(1, 2), (2, 3), (3, 4), (1, 3), (2, 4)]

def inE (e : Nat × Nat) : String := s!"in({e.1},{e.2})"
def outE (e : Nat × Nat) : String := s!"out({e.1},{e.2})"
def reach (n : Nat) : String := s!"reach({n})"

def hamiltonian : Program String :=
  -- choose each edge, or not
  (hedges.flatMap fun e =>
      [ { head := inE e, neg := [outE e] }, { head := outE e, neg := [inE e] } ]) ++
  -- out-degree ≤ 1 and in-degree ≤ 1
  (hedges.flatMap fun e => (hedges.filter fun e' =>
      (e.1 == e'.1 && e.2 != e'.2) || (e.2 == e'.2 && e.1 != e'.1)).map fun e' =>
      constraint [inE e, inE e']) ++
  -- reachability from node 1 along chosen edges
  ({ head := reach 1 } :: hedges.map fun e => { head := reach e.2, pos := [reach e.1, inE e] }) ++
  -- every node must be reached
  (hnodes.map fun n => ({ head := "bot", neg := [reach n, "bot"] } : Rule String))

/-- The path `1 → 2 → 3 → 4`, with the other two edges left out. -/
def hamPath : List String :=
  [inE (1, 2), inE (2, 3), inE (3, 4), outE (1, 3), outE (2, 4)] ++
    hnodes.map reach

#guard IsStableModelFast hamiltonian hamPath
-- dropping an edge from the path leaves node 4 unreached
#guard !IsStableModelFast hamiltonian
  ([inE (1, 2), inE (2, 3), outE (3, 4), outE (1, 3), outE (2, 4)] ++ [reach 1, reach 2, reach 3])
-- taking both edges out of node 1 violates the out-degree constraint
#guard !IsStableModelFast hamiltonian
  ([inE (1, 2), inE (1, 3), inE (3, 4), outE (2, 3), outE (2, 4)] ++ hnodes.map reach)

/-! ## Blocks world.

Two blocks on a table, two time steps, one move per step. `on(X,Y,T)` is the
fluent, `move(X,Y,T)` the action, and the frame axiom carries `on` forward
unless the block is moved. -/

def steps : List Nat := [0, 1]

def blocks : List String := ["a", "b"]

def locs : List String := ["a", "b", "t"]

def onA (x y : String) (t : Nat) : String := s!"on({x},{y},{t})"
def moveA (x y : String) (t : Nat) : String := s!"move({x},{y},{t})"

/-- The actions available at step `t`: every legal move, plus doing nothing. -/
def actions (t : Nat) : List String :=
  s!"noop({t})" :: blocks.flatMap fun x => (locs.filter (· != x)).map fun y => moveA x y t

/-- Exactly one of `as` holds: each alternative denies all the others. -/
def pickOne (as : List String) : Program String :=
  as.map fun a => { head := a, neg := as.filter (· != a) }

/-- One action per step; `on` follows from moves and from inertia; a block
    may not be moved onto an occupied one. -/
def blocksWorld : Program String :=
  -- initial state: both blocks on the table
  [ { head := onA "a" "t" 0 }, { head := onA "b" "t" 0 } ] ++
  -- choose exactly one action per step
  (steps.flatMap fun t => pickOne (actions t)) ++
  -- effect of a move
  (steps.flatMap fun t => blocks.flatMap fun x => (locs.filter (· != x)).map fun y =>
      ({ head := onA x y (t + 1), pos := [moveA x y t] } : Rule String)) ++
  -- inertia: what is not moved stays put
  (steps.flatMap fun t => blocks.flatMap fun x => locs.flatMap fun y =>
      (if y == x then [] else
        [({ head := onA x y (t + 1)
          , pos := [onA x y t]
          , neg := (locs.filter (· != x)).map (moveA x · t) } : Rule String)])) ++
  -- a block with something on it cannot be moved onto
  (steps.flatMap fun t => blocks.flatMap fun x => blocks.flatMap fun y =>
      (if x == y then [] else
        [constraint [moveA x y t, onA "a" y t], constraint [moveA x y t, onA "b" y t]]))

/-- Move `a` onto `b` at step 0, then leave everything alone. -/
def blocksPlan : List String :=
  [ onA "a" "t" 0, onA "b" "t" 0
  , moveA "a" "b" 0
  , onA "a" "b" 1, onA "b" "t" 1
  , "noop(1)"
  , onA "a" "b" 2, onA "b" "t" 2 ]

#guard IsStableModelFast blocksWorld blocksPlan
-- the same plan without its effect is not closed under the rules
#guard !IsStableModelFast blocksWorld (blocksPlan.filter (· != onA "a" "b" 1))

end LeanASP.Puzzles
