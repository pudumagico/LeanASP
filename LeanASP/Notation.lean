import LeanASP.FirstOrder

/-!
# Surface notation for rules

`{ head := "a", pos := ["b"], neg := ["c"] }` is precise and unreadable. This
file adds the ASP-shaped notation

    "a" ⟵ ["b"] ∣ not ["c"]        for   a ← b, not c.
    "a" ⟵ ["b"]                    for   a ← b.
    fact "a"                        for   a.

and, for first-order rules,

    atm"reach"("Y") ⟸ [atm"reach"("X"), atm"edge"("X", "Y")]

`⟵` is `\l==`, `⟸` is `\L==` and `∣` is `\|` (U+2223, not the ASCII bar,
which Lean uses for alternatives). In `atm"p"("X", "a")` an argument starting
with an upper-case letter is a variable and anything else a constant, as in
every ASP dialect.
-/

namespace LeanASP

/-- `head ⟵ pos ∣ not neg`, and `head ⟵ pos` when there is no negative body. -/
syntax:60 term:61 " ⟵ " term:61 (" ∣ not " term:61)? : term

macro_rules
  | `($h ⟵ $pos) => `(Rule.mk $h $pos [])
  | `($h ⟵ $pos ∣ not $neg) => `(Rule.mk $h $pos $neg)

/-- A fact `a.` -/
def fact {α : Type} (a : α) : Rule α := { head := a }

/-! ## First-order atoms and rules. -/

/-- Upper-case initial means a variable. -/
def mkTerm (s : String) : Term :=
  if s.isEmpty then .const s else if (s.get 0).isUpper then .var s else .const s

/-- `atm"p"("t₁", …)`, and `atm"p"` for a nullary predicate. -/
syntax:max "atm" str "(" str,* ")" : term
syntax:max "atm" str : term

macro_rules
  | `(atm $p:str ($args,*)) => do
      let ts ← args.getElems.mapM fun a => `(mkTerm $a)
      `(FOAtom.mk $p [$ts,*])
  | `(atm $p:str) => `(FOAtom.mk $p [])

/-- `head ⟸ pos ∣ not neg` for rules with variables. -/
syntax:60 term:61 " ⟸ " term:61 (" ∣ not " term:61)? : term

macro_rules
  | `($h ⟸ $pos) => `(FORule.mk $h $pos [])
  | `($h ⟸ $pos ∣ not $neg) => `(FORule.mk $h $pos $neg)

section Examples

/-- `a ← b, not c.` -/
example : Rule String := "a" ⟵ ["b"] ∣ not ["c"]

#guard ("a" ⟵ ["b"] ∣ not ["c"]) == ({ head := "a", pos := ["b"], neg := ["c"] } : Rule String)
#guard ("a" ⟵ ["b"]) == ({ head := "a", pos := ["b"] } : Rule String)
#guard fact "a" == ({ head := "a" } : Rule String)

/-- The even loop, written in the surface syntax. -/
def choiceProgram : Program String :=
  [ "p" ⟵ [] ∣ not ["q"]
  , "q" ⟵ [] ∣ not ["p"] ]

#guard choiceProgram.stableModelsFast.length == 2

/-- Reachability, in surface syntax; the same program as `reachExample`. -/
def reachSurface : FOProgram :=
  [ atm"edge"("a", "b") ⟸ []
  , atm"edge"("b", "c") ⟸ []
  , atm"edge"("c", "d") ⟸ []
  , atm"reach"("a") ⟸ []
  , atm"reach"("Y") ⟸ [atm"reach"("X"), atm"edge"("X", "Y")] ]

#guard reachSurface == reachExample

/-- 3-colouring, in surface syntax. -/
def colourSurface : FOProgram :=
  [ atm"col"("X", "r") ⟸ [atm"node"("X")] ∣ not [atm"col"("X", "g"), atm"col"("X", "b")]
  , atm"col"("X", "g") ⟸ [atm"node"("X")] ∣ not [atm"col"("X", "r"), atm"col"("X", "b")]
  , atm"col"("X", "b") ⟸ [atm"node"("X")] ∣ not [atm"col"("X", "r"), atm"col"("X", "g")] ]

#guard colourSurface.length == 3
#guard (colourSurface.map FORule.vars).all (· == ["X"])

end Examples

end LeanASP
