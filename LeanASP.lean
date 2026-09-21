-- Root: re-export every layer of the development.
import LeanASP.Core            -- syntax, reduct, stable models, enumerators
import LeanASP.Theorems        -- soundness, completeness, minimality, support
import LeanASP.Completion      -- supported models, Fages' theorem
import LeanASP.Formula         -- propositional syntax, Clark completion
import LeanASP.LoopFormulas    -- Lin–Zhao, unfounded-set form
import LeanASP.Dependency      -- positive dependency graph, loops, Lin–Zhao proper
import LeanASP.HT              -- here-and-there logic, equilibrium models
import LeanASP.StrongEquivalence -- strong equivalence = HT equivalence
import LeanASP.Modularity     -- positive programs, constraints, splitting
import LeanASP.Disjunctive     -- disjunctive heads, minimal-model semantics
import LeanASP.Extensions      -- choice rules, cardinality/weight/aggregate bounds
import LeanASP.FirstOrder      -- variables and the grounder
import LeanASP.Interner        -- renaming invariance, interning atoms as `Nat`
import LeanASP.Alternating    -- alternating fixpoint, well-founded pruning
import LeanASP.Certificate     -- derivation certificates, `asp_check`
import LeanASP.Notation        -- surface syntax for rules
import LeanASP.Clingo          -- export to clingo
import LeanASP.Examples        -- worked examples
import LeanASP.Puzzles         -- queens, Hamiltonian path, blocks world
import LeanASP.Benchmarks     -- competition-style encodings, miniature instances
