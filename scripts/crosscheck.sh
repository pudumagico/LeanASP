#!/usr/bin/env bash
# Cross-check LeanASP's answer sets against clingo.
#
#   ./scripts/crosscheck.sh [dir]
#
# Emits each example program in clingo syntax. For the programs LeanASP can
# enumerate, it compares the answer sets *element by element*; for the rest
# (where the 2^{|open heads|} search is too slow) it only reports clingo's
# count.
set -euo pipefail
dir="${1:-/tmp/leanasp-crosscheck}"
command -v clingo >/dev/null || { echo "clingo not found"; exit 1; }
lake build >/dev/null

# clingo's answer sets, one per line, atoms sorted, lines sorted.
# clingo exits 10/20/30 to report satisfiability, so its status is ignored.
clingo_sets() {
  { clingo 0 "$1" --verbose=0 2>/dev/null || true; } \
    | { grep -vE '^(SATISFIABLE|UNSATISFIABLE)$' || true; } \
    | while IFS= read -r line; do
        printf '%s\n' "$(printf '%s\n' "$line" | tr ' ' '\n' | sort | tr '\n' ' ' | sed 's/ *$//')"
      done | sort
}

status=0
while read -r name lean_count; do
  lp="$dir/$name.lp"
  clingo_count=$(clingo 0 "$lp" 2>/dev/null | awk '/^Models/ {print $3}' || true)
  clingo_count=${clingo_count%+}
  if [ "$lean_count" = "-1" ]; then
    printf '%-12s lean=(not enumerated) clingo=%s\n' "$name" "$clingo_count"
    continue
  fi
  clingo_sets "$lp" > "$dir/$name.clingo.sets"
  sort "$dir/$name.lean.sets" | sed '/^$/d;s/ *$//' > "$dir/$name.lean.norm"
  sed '/^$/d' "$dir/$name.clingo.sets" > "$dir/$name.clingo.norm"
  if diff -q "$dir/$name.lean.norm" "$dir/$name.clingo.norm" >/dev/null; then
    printf '%-12s lean=%s clingo=%s  answer sets identical\n' "$name" "$lean_count" "$clingo_count"
  else
    printf '%-12s lean=%s clingo=%s  MISMATCH\n' "$name" "$lean_count" "$clingo_count"
    diff "$dir/$name.lean.norm" "$dir/$name.clingo.norm" | head -6
    status=1
  fi
done < <(lake env lean --run scripts/crosscheck.lean "$dir")
exit $status
