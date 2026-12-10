#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
python3 -B verification/check.py
[[ $(cat lean-toolchain) == leanprover/lean4:v4.35.0 ]]
[[ $(lean --version) == *'commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc,'* ]]
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-4}
mkdir -p .lake/verification
logs=$(mktemp -d .lake/verification/run.XXXXXX)
trap 'status=$?; printf "overall\t%s\n" "$status" >> "$logs/status.tsv"' EXIT
run() {
  local name=$1 status=0
  shift
  "$@" > "$logs/$name.log" 2>&1 || status=$?
  printf '%s\t%s\n' "$name" "$status" | tee -a "$logs/status.tsv"
  tail -n 6 "$logs/$name.log"
  return "$status"
}
run build lake --no-ansi build
run solution lake --no-ansi build +PaperComparator.Solution
run statements-and-axioms lake env lean -DautoImplicit=false verification/Check.lean
run axiom-policy python3 -B verification/check.py --axiom-log "$logs/statements-and-axioms.log"
