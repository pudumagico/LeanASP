import LeanASP.FirstOrder

/-!
# Exporting to `clingo` syntax

Cross-checking against a real solver is the cheapest sanity check available,
and it only needs a printer. `Program.toClingo` emits the program in
`clingo`'s input language; feeding it to `clingo 0` and comparing the answer
sets with `Program.stableModelsFast` validates the semantics end to end.

The one idiom worth recognising is the constraint encoding `bot ← body, not
bot`, which is printed back as `:- body.`
-/

namespace LeanASP

variable {α : Type} [ToString α]

/-- Body literals of `r`, `not`-prefixed where needed. -/
def Rule.bodyStrings (r : Rule α) : List String :=
  r.pos.map toString ++ r.neg.map (fun n => "not " ++ toString n)

/-- One rule in `clingo` syntax. A rule whose head is the sink atom `bot` and
    whose negative body contains `bot` is printed as an integrity constraint. -/
def Rule.toClingo (r : Rule α) : String :=
  let isConstraint := toString r.head == "bot" && r.neg.any (fun n => toString n == "bot")
  let lits :=
    if isConstraint then
      r.pos.map toString ++ (r.neg.filter (fun n => toString n != "bot")).map
        (fun n => "not " ++ toString n)
    else r.bodyStrings
  let head := if isConstraint then "" else toString r.head
  if lits.isEmpty then head ++ "." else head ++ " :- " ++ String.intercalate ", " lits ++ "."

/-- The whole program, one rule per line. -/
def Program.toClingo (P : Program α) : String :=
  String.intercalate "\n" (P.map Rule.toClingo)

/-! ## Examples. -/

def constraintExample : Program String :=
  [ { head := "p", neg := ["q"] }
  , { head := "q", neg := ["p"] }
  , { head := "bot", pos := ["p"], neg := ["bot"] } ]

#guard constraintExample.toClingo ==
  "p :- not q.\nq :- not p.\n :- p."

#eval IO.println reachGround.toClingo
#eval IO.println colourGround.toClingo

end LeanASP
