#!/usr/bin/env bash
# Cross-check LeanASP's answer sets against clingo.
#
#   ./scripts/crosscheck.sh [dir] [budget]
#
# Emits every program of the suite in clingo syntax, then compares the answer
# sets *element by element*. `budget` is the largest well-founded window the
# search is allowed: a program with `w` undecided atoms costs `2^w` candidates,
# so anything above the budget is emitted and counted by clingo alone rather
# than hanging the suite. Default 14, which keeps the whole run under a minute.
set -euo pipefail
dir="${1:-/tmp/leanasp-crosscheck}"
budget="${2:-14}"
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
while read -r name lean_count window ms; do
  lp="$dir/$name.lp"
  clingo_count=$(clingo 0 "$lp" 2>/dev/null | awk '/^Models/ {print $3}' || true)
  clingo_count=${clingo_count%+}
  if [ "$lean_count" = "-1" ]; then
    printf '%-12s window=%-3s lean=(over budget %s) clingo=%s\n' \
      "$name" "$window" "$budget" "$clingo_count"
    continue
  fi
  clingo_sets "$lp" > "$dir/$name.clingo.sets"
  sort "$dir/$name.lean.sets" | sed '/^$/d;s/ *$//' > "$dir/$name.lean.norm"
  sed '/^$/d' "$dir/$name.clingo.sets" > "$dir/$name.clingo.norm"
  if diff -q "$dir/$name.lean.norm" "$dir/$name.clingo.norm" >/dev/null; then
    printf '%-12s window=%-3s lean=%-4s clingo=%-4s %6sms  answer sets identical\n' \
      "$name" "$window" "$lean_count" "$clingo_count" "$ms"
  else
    printf '%-12s window=%-3s lean=%-4s clingo=%-4s %6sms  MISMATCH\n' \
      "$name" "$window" "$lean_count" "$clingo_count" "$ms"
    diff "$dir/$name.lean.norm" "$dir/$name.clingo.norm" | head -6
    status=1
  fi
done < <(lake env lean --run scripts/crosscheck.lean "$dir" "$budget")
exit $status
