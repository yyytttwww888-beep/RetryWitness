#!/bin/sh
set -eu
moon check
moon test
moon build
check_case() {
  actual=$(moon run . -- "$(cat "fixtures/$1.jsonl")")
  echo "$1 $actual"
  test "$actual" = "$2"
}
check_case drift 'KEY_CHANGED after=unknown lines=1,2'
check_case replay 'MISSING_KEY after=ok lines=1,2'
check_case reuse 'KEY_REUSED after=unknown lines=1,2'
check_case rejected 'NO_RETRY_RISK'
