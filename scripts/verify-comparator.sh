#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"
case "${1:-asymptotics}" in
  asymptotics|painleve|nanoda) group=${1:-asymptotics} ;;
  *) printf 'Usage: %s [asymptotics|painleve|nanoda]\n' "$0" >&2; exit 2 ;;
esac
[[ $# -le 1 ]]
[[ $(uname -s) == Linux ]]
[[ $(lean --version) == *'commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc,'* ]]
python3 -B verification/check.py
mkdir -p .lake/verification
logs=$(mktemp -d .lake/verification/comparator.XXXXXX)
trap 'status=$?; printf "overall\t%s\n" "$status" >> "$logs/status.tsv"' EXIT
printf 'Logs at %s\n' "$logs"
# Warm the vendored path packages before the judge's read-only source mounts.
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-4}
lake --no-ansi build > "$logs/build.log" 2>&1
# Supply /run/user in a private outer namespace for hosts lacking that mount point.
# Lake invokes its supported sandbox for every judged build, export and replay.
bwrap --unshare-user --unshare-pid --ro-bind / / \
  --bind "$root/.lake" "$root/.lake" --tmpfs /tmp --tmpfs /run --dir /run/user \
  --proc /proc --dev /dev --die-with-parent --chdir "$root" -- \
  timeout "${COMPARATOR_TIMEOUT:-2700}" lake comparator --config "comparators/$group.json" \
  > "$logs/comparator.log" 2>&1
cat "$logs/comparator.log"
grep -Fxq 'Your solution is okay!' "$logs/comparator.log"
