import LeanASP
open LeanASP LeanASP.Puzzles

/-- Sort a list of strings, so that answer sets can be compared literally. -/
def sortStrings (l : List String) : List String :=
  (l.toArray.qsort (fun a b => a < b)).toList

/-- One answer set per line, atoms sorted, lines sorted. -/
def renderSets (xs : List (Interp String)) : String :=
  String.intercalate "\n"
    (sortStrings (xs.map fun I => String.intercalate " " (sortStrings I.eraseDups)))

/-- Programs to cross-check, with the LeanASP answer sets where the
    `2^{|open heads|}` enumeration is cheap enough (`none` = not enumerated). -/
def suite : List (String × Program String × Option (List (Interp String))) :=
  [ ("choice",      choiceProgram,       some choiceProgram.stableModelsWF)
  , ("cycle",       cycleProgram,        some cycleProgram.stableModelsWF)
  , ("loop",        loopProgram,         some loopProgram.stableModelsWF)
  , ("constraint",  constraintExample,   some constraintExample.stableModelsWF)
  , ("split",       splitEx,             some splitEx.stableModelsWF)
  , ("queens4",     queens4,             none)   -- 2^17 candidates: ~1 min
  , ("hamiltonian", hamiltonian,         some hamiltonian.stableModelsWF)
  , ("blocks",      blocksWorld,         none) ]

def emit (dir name : String) (P : Program String) (sets : Option (List (Interp String))) :
    IO Unit := do
  IO.FS.writeFile s!"{dir}/{name}.lp" (P.toClingo ++ "\n")
  match sets with
  | none => IO.println s!"{name} -1"
  | some xs =>
      IO.FS.writeFile s!"{dir}/{name}.lean.sets" (renderSets xs ++ "\n")
      IO.println s!"{name} {xs.length}"

def main (args : List String) : IO Unit := do
  let dir := args.headD "/tmp/leanasp-crosscheck"
  IO.FS.createDirAll dir
  for (name, P, sets) in suite do
    emit dir name P sets
  -- ground first-order programs, over `GroundAtom`
  let reachSets := reachGround.stableModelsWF.map (fun I => I.map toString)
  IO.FS.writeFile s!"{dir}/reach.lp" (reachGround.toClingo ++ "\n")
  IO.FS.writeFile s!"{dir}/reach.lean.sets" (renderSets reachSets ++ "\n")
  IO.println s!"reach {reachSets.length}"
  let colourSets := colourGround.stableModelsWF.map (fun I => I.map toString)
  IO.FS.writeFile s!"{dir}/colour.lp" (colourGround.toClingo ++ "\n")
  IO.FS.writeFile s!"{dir}/colour.lean.sets" (renderSets colourSets ++ "\n")
  IO.println s!"colour {colourSets.length}"
