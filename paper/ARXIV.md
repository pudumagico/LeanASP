# arXiv submission — paste-ready metadata

**File to upload:** `paper/leanasp.tex` (single file, no figures, no `.bib`,
references inline via `thebibliography`). Compiles with plain TeX Live; verified
with Tectonic, 5 pages, no unresolved citations.

## Fields

**Title**

    LeanASP: An Executable and Cross-Checked Formalisation of the Stable-Model Semantics in Lean 4

**Authors**

    Nelson Higuera Ruiz

**Abstract** (plain text, no LaTeX — copy from the compiled PDF's abstract)

    We present LeanASP, a self-contained formalisation of the propositional
    stable-model semantics of Answer Set Programming in Lean 4, using only the
    standard library and containing no sorry. Every definition in the development
    is executable, and every semantics in the chain -- reduct, completion, loop
    formulas, here-and-there, extensions -- is proved to agree with the others:
    Gelfond-Lifschitz in minimality form, Fages' tightness theorem, Lin-Zhao in
    its proper loop form, Pearce's equilibrium characterisation, strong
    equivalence as here-and-there equivalence (Lifschitz-Pearce-Valverde), and the
    Lifschitz-Turner splitting theorem. Because the definitions compute, the
    development doubles as an ASP solver: it enumerates answer sets, exports to
    clingo syntax, propagates through the well-founded window, and its output is
    cross-checked element-by-element against clingo on a suite of worked examples
    and puzzles.

**Primary category:** `cs.LO` — Logic in Computer Science
**Cross-list:** `cs.AI`

**Comments field**

    19 Lean 4 modules, ~6,000 lines, standard library only, no sorry, no axioms.
    Cross-checked against clingo 5.7.1. Artifact: https://github.com/pudumagico/LeanASP

**License:** arXiv non-exclusive default, or CC-BY-4.0. Note the *code* is
Apache-2.0; the two are independent choices.

**Endorsement:** not needed — you have prior arXiv submissions.

## What was verified on 2026-12-01, and how

- `lake build` with Lean v4.14.0 (installed via elan): 22 targets, exit 0.
- `./scripts/crosscheck.sh` against clingo 5.7.1: 10 programs, 8 element-by-element
  identical, 2 compared by count only (queens4, blocks) per the script's design.
- `grep` for `sorry` outside comments: 0. `axiom`/`constant`: 0. `unsafe`: 0.
  `native_decide`: 0 (one comment asserts its absence; confirmed).
- 19 modules, 5,970 lines of Lean, 12 worked examples — matches the paper.

## Before you press submit

1. **Blocker: the repo is private.** Both §5 and §6 point at
   `https://github.com/pudumagico/LeanASP`, which currently 404s for anyone but
   you. Make it public first, or drop the URLs.
2. **`.claude/` is still committed** in the repo. Strip it before the repo goes
   public — same cleanup `neuro-aspmc` got.
3. **`LICENSE` is Apache-2.0** and is now in the repo, matching §5.
4. **No affiliation on the paper.** arXiv will ask for one at submission; the
   paper's title block currently has only your name.
5. **The LNCS TOC gap is still open** (LPNMR, JELIA, ICLP, ASPOCP, NMR, CILC, KR,
   plus the possibility of a Proeckl paper or a TU Wien repositum version of his
   thesis). §5's "to our knowledge" and "first *published*" hedge on this. If you
   want that closed before submitting, it needs a browser session — I cannot pass
   DBLP's bot challenge from here.
6. **Talk to Proeckl or his supervisor** before this goes up, not after. The
   overlap is inside your institute; a coordinated story beats two preprints
   colliding.
