#!/bin/sh
set -eu
cd "$(dirname "$0")"
for f in main.mbt audit_wbtest.mbt matrix_wbtest.mbt moon.mod moon.pkg LICENSE README.md fixtures/drift.jsonl fixtures/replay.jsonl fixtures/reuse.jsonl fixtures/rejected.jsonl; do
  test -s "$f" || { echo "Missing or empty: $f" >&2; exit 1; }
done
moon version --all
sh verify.sh
sh practice.sh
for n in 0 2; do
  code=0
  if [ "$n" = 0 ]; then
    result=$(moon run .) || code=$?
  else
    result=$(moon run . -- a b) || code=$?
  fi
  test "$code" = 2
  test "$result" = 'Usage: pass one synthetic JSONL string'
done
echo 'Preflight passed'
