#!/bin/sh
set -eu
try_input() {
  code=0
  actual=$(moon run . -- "$1") || code=$?
  case "$2" in INVALID*) test "$code" = 2 ;; *) test "$code" = 0 ;; esac
  printf '%s\n' "$actual"
  test "$actual" = "$2"
}
data=$(sed 's/"b"/"a"/' fixtures/drift.jsonl)
try_input "$data" 'KEY_REUSED after=unknown lines=1,2'
try_input "$data
{\"status\":\"ok\",\"key\":\"c\"}" 'KEY_CHANGED after=unknown lines=1,3'
try_input "$data
{" 'INVALID line=3 reason=json'
try_input '' 'INVALID empty'
try_input '{"status":"ok","key":"a"}
{"status":"rejected","key":"b"}' 'NO_RETRY_RISK'
try_input '{"status":"ok","key":"a"}
{"status":"rejected","key":"b"}
{"status":"unknown","key":"c"}' 'KEY_CHANGED after=ok lines=1,3'
try_input '{"status":"unknown","key":"  "}
{"status":"ok","key":"  "}' 'MISSING_KEY after=unknown lines=1,2'
try_input '{"status":"ok","key":" a"}
{"status":"ok","key":"a"}' 'KEY_CHANGED after=ok lines=1,2'
test "$(sh sample.sh fixtures/drift.jsonl)" = 'KEY_CHANGED after=unknown lines=1,2'
for path in fixtures fixtures/nonexistent.jsonl; do
  code=0
  sh sample.sh "$path" 2>/dev/null || code=$?
  test "$code" = 2
done
