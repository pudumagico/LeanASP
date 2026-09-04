import LeanASP.Core

/-!
# Surface notation for rules

`{ head := "a", pos := ["b"], neg := ["c"] }` is precise and unreadable. This
file adds the ASP-shaped notation

    "a" ⟵ ["b"] ∣ not ["c"]        for   a ← b, not c.
    "a" ⟵ ["b"]                    for   a ← b.
    fact "a"                        for   a.

`⟵` is `\l==` and `∣` is `\|` (U+2223, not the ASCII bar, which Lean uses for
alternatives).
-/

namespace LeanASP

/-- `head ⟵ pos ∣ not neg`, and `head ⟵ pos` when there is no negative body. -/
syntax:60 term:61 " ⟵ " term:61 (" ∣ not " term:61)? : term

macro_rules
  | `($h ⟵ $pos) => `(Rule.mk $h $pos [])
  | `($h ⟵ $pos ∣ not $neg) => `(Rule.mk $h $pos $neg)

/-- A fact `a.` -/
def fact {α : Type} (a : α) : Rule α := { head := a }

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

end Examples

end LeanASP
