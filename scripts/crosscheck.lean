import LeanASP
open LeanASP LeanASP.Puzzles

/-- Programs to cross-check, with the LeanASP answer-set count where the
    `2^{|open heads|}` enumeration is cheap enough (`-1` = not enumerated). -/
def suite : List (String × Program String × Int) :=
  [ ("choice",      choiceProgram,       (choiceProgram.stableModelsFast.length : Int))
  , ("cycle",       cycleProgram,        (cycleProgram.stableModelsFast.length : Int))
  , ("loop",        loopProgram,         (loopProgram.stableModelsFast.length : Int))
  , ("constraint",  constraintExample,   (constraintExample.stableModelsFast.length : Int))
  , ("queens4",     queens4,             -1)
  , ("hamiltonian", hamiltonian,         -1)
  , ("blocks",      blocksWorld,         -1) ]

def main (args : List String) : IO Unit := do
  let dir := args.headD "/tmp/leanasp-crosscheck"
  IO.FS.createDirAll dir
  for (name, P, n) in suite do
    IO.FS.writeFile s!"{dir}/{name}.lp" (P.toClingo ++ "\n")
    IO.println s!"{name} {n}"
  -- ground first-order programs too
  IO.FS.writeFile s!"{dir}/reach.lp" (reachGround.toClingo ++ "\n")
  IO.println s!"reach {reachGround.stableModelsFast.length}"
  IO.FS.writeFile s!"{dir}/colour.lp" (colourGround.toClingo ++ "\n")
  IO.println s!"colour {colourGround.stableModelsFast.length}"
