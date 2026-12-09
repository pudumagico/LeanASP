# LeanASP — arXiv submission checklist

Draft source: `paper/leanasp.tex` (plain `article` class, standard TeX Live only).

## Blockers that are yours to clear

1. **Licence.** The repo has no `LICENSE` file. Both prior artefacts also lack
   one, which is exactly why nobody could build on them. Add one — Apache-2.0
   or MIT — before the repo goes public, or the "available at" claim in §6 is
   hollow. This is the single cheapest improvement to the artefact.
2. **Make the repo public**, or keep it private and remove the §6 URL until the
   paper is out. A private repo behind a published claim is worse than no claim.
3. **Strip `.claude/`** from the repo before publishing (it holds agent scratch
   files). `neuro-aspmc` already went through this cleanup — same treatment.
4. **Affiliation line.** §title block currently reads `CENIA, Chile`; confirm.
5. **Fill in the Conclusion.** Left as a placeholder on purpose: it should state
   the follow-up only after the framing is settled.

## Verified on 2026-12-01 (I ran these)

- **`lake build`** with Lean v4.14.0 installed via elan: 22 targets, exit 0.
- **`./scripts/crosscheck.sh`** against clingo 5.7.1: 10 programs, 8 compared
  element by element and identical, 2 (queens4, blocks) compared by count only —
  the script's documented fallback when enumeration is too large.
- **`grep` for `sorry` outside comments: 0.** `axiom`/`constant`: 0. `unsafe`: 0.
  `native_decide`: 0 — the single textual hit is a comment asserting its absence.
- **Counts that match the paper:** 19 modules, 5,970 lines, 12 worked examples.

## Still not verified by me

- **The artefact facts you quote after any edit.** The numbers above were checked
  on 2026-12-01; re-check any you change.
- **The prior-art search.** arXiv API, Crossref, and GitHub repo search came back
  clean on 2026-12-01. DBLP (Anubis bot wall), Semantic Scholar and OpenAlex
  (HTTP 429) were unreachable, and Google Scholar is blocked. **LNCS venue TOCs
  are unchecked**: LPNMR, JELIA, ICLP main and Technical Communications (EPTCS),
  ASPOCP and NMR (CEUR), CILC, KR. A formalisation published there without a
  public repo would not have shown up. The paper's `to our knowledge` hedge is
  doing real work until this is closed.
- **Citations.** `docs/comparison.md` states in its own first paragraphs that its
  claims about other systems are from memory and must be re-checked. Nothing from
  that file was copied into the draft; the named works in §5 are the ones with
  identifiers attached.

## Before you upload

- Primary category `cs.LO`, cross-list `cs.AI`. No endorsement needed — you have
  prior arXiv submissions (2607.28086, 2606.03269, 2410.09428).
- `pdflatex` is not installed here, so the draft has never been compiled. Two
  passes of `pdflatex leanasp` should do it; the source avoids exotic packages
  deliberately.
- arXiv wants `learxiv`-friendly input: this file plus nothing else. No figures,
  no bibliography file — all citations are inline with identifiers, which is
  acceptable for a technical report but weak for a venue submission. If this
  grows into a CPP/ITP or ICLP-TC submission, a real `.bib` is needed.
- Suggested comment field: `19 modules, ~6k lines of Lean 4, no sorry; cross-checked against clingo`.

## What this achieves, and what it does not

It timestamps the claim and makes it citable. It does **not** adjudicate priority
against the two unpublished artefacts, which predate the here-and-there layer of
this development. The framing in §5 exists so that a later paper by Heuer or
Proeckl cannot be used to characterise this work as scooped — you name them first,
precisely, and state what is and is not shared.
