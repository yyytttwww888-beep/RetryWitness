#!/bin/sh
# Only for small synthetic files. Argument text can be visible to other processes.
set -eu
if [ "$#" -ne 1 ] || [ ! -f "$1" ] || [ ! -r "$1" ]; then
  echo 'Usage: sh sample.sh <readable synthetic JSONL file>' >&2
  exit 2
fi
size=$(wc -c < "$1") || exit 2
if [ "$size" -gt 32768 ]; then
  echo 'Synthetic sample exceeds 32768 bytes' >&2
  exit 2
fi
data=$(cat < "$1") || exit 2
exec moon run . -- "$data"
