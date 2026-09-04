#!/usr/bin/env bash
# Cross-check LeanASP's answer sets against clingo.
#
#   ./scripts/crosscheck.sh
#
# Emits each example program in clingo syntax, counts its answer sets with
# clingo, and compares with LeanASP's own count where the enumeration is
# cheap enough to run (programs marked -1 are only counted by clingo).
set -euo pipefail
dir="${1:-/tmp/leanasp-crosscheck}"
command -v clingo >/dev/null || { echo "clingo not found"; exit 1; }
lake build >/dev/null
status=0
while read -r name lean_count; do
  # clingo exits 10/20/30 to report satisfiability, so ignore its status
  clingo_count=$(clingo 0 "$dir/$name.lp" 2>/dev/null | awk '/^Models/ {print $3}' || true)
  clingo_count=${clingo_count%+}
  if [ "$lean_count" = "-1" ]; then
    printf '%-12s lean=(not enumerated) clingo=%s\n' "$name" "$clingo_count"
  elif [ "$lean_count" = "$clingo_count" ]; then
    printf '%-12s lean=%s clingo=%s  ok\n' "$name" "$lean_count" "$clingo_count"
  else
    printf '%-12s lean=%s clingo=%s  MISMATCH\n' "$name" "$lean_count" "$clingo_count"
    status=1
  fi
done < <(lake env lean --run scripts/crosscheck.lean "$dir")
exit $status
