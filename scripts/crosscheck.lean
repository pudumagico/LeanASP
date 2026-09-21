import LeanASP
open LeanASP LeanASP.Puzzles LeanASP.Benchmarks

/-- Sort a list of strings, so that answer sets can be compared literally. -/
def sortStrings (l : List String) : List String :=
  (l.toArray.qsort (fun a b => a < b)).toList

/-- One answer set per line, atoms sorted, lines sorted. -/
def renderSets (xs : List (Interp String)) : String :=
  String.intercalate "\n"
    (sortStrings (xs.map fun I => String.intercalate " " (sortStrings I.eraseDups)))

/-- The hand-written propositional programs, then the competition-style
    benchmarks with their atoms printed to `String`, so that one code path
    covers both. -/
def suite : List (String × Program String) :=
  [ ("choice", choiceProgram)
  , ("cycle", cycleProgram)
  , ("loop", loopProgram)
  , ("constraint", constraintExample)
  , ("split", splitEx)
  , ("queens4", queens4)
  , ("hamiltonian", hamiltonian)
  , ("blocks", blocksWorld) ] ++
  benchmarks.map fun b => (b.name, b.program.mapAtoms toString)

/-- Emit every program in `clingo` syntax, and enumerate the ones whose
    well-founded window fits the budget.

    One line per program: `name answer-sets window milliseconds`, with `-1`
    for the answer-set count where the window exceeds `2^budget` candidates
    and only `clingo` runs. -/
def main (args : List String) : IO Unit := do
  let dir := args.headD "/tmp/leanasp-crosscheck"
  let budget := (args.getD 1 "14").toNat?.getD 14
  IO.FS.createDirAll dir
  for (name, P) in suite do
    IO.FS.writeFile s!"{dir}/{name}.lp" (P.toClingo ++ "\n")
    let window := P.wfOpen.length
    if window > budget then
      IO.println s!"{name} -1 {window} 0"
    else
      let start ← IO.monoMsNow
      let sets := P.stableModelsWF
      IO.FS.writeFile s!"{dir}/{name}.lean.sets" (renderSets sets ++ "\n")
      let elapsed := (← IO.monoMsNow) - start
      IO.println s!"{name} {sets.length} {window} {elapsed}"
