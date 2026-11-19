#!/usr/bin/env bash
set -eu
stage="$1"; target="$2"; script="$3"; shift 3
mkdir -p logs/locks
lock="logs/locks/${stage}.lock"
tries=0
until mkdir "$lock" 2>/dev/null; do
  tries=$((tries + 1))
  if [ "$tries" -gt 3000 ]; then echo "Timed out waiting for $stage" >&2; exit 1; fi
  sleep 0.2
done
trap 'rmdir "$lock"' EXIT
trap 'exit 1' HUP INT TERM
outputs="${STAGE_OUTPUTS:-$target}"
needs=0; stale=0
for output in $outputs; do
  if [ ! -e "$output" ]; then needs=1; continue; fi
  for input in "$@"; do
    if [ "$input" -nt "$output" ]; then needs=1; stale=1; fi
  done
done
if [ "$needs" -eq 1 ]; then
  "${RSCRIPT:-Rscript}" --vanilla "$script"
  # Real input changes invalidate every output once; missing-only recovery keeps
  # byte-identical siblings' mtimes, so already-checked consumers remain current.
  if [ "$stale" -eq 1 ]; then
    for output in $outputs; do test -e "$output"; touch "$output"; done
  fi
fi
test -e "$target"
