#!/usr/bin/env bash
# smoke test. uses a temp dir, never the real inbox.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export FOXREMIND_HOME="$tmp/home"
export FOXREMIND_INBOX="$tmp/inbox.md"
export FOXREMIND_NOTIFY=0
F=./foxremind

out=$("$F" in 0 seconds hello from the test)
echo "$out" | grep -q 'foxremind: #'
"$F" list | grep -q 'hello from the test'
"$F" list | grep -q '(due)'
"$F" check | grep -q 'delivered #.*hello from the test'
grep -q 'hello from the test' "$FOXREMIND_INBOX"
test -z "$("$F" check)"

if "$F" cancel deadbeef >/dev/null 2>&1; then
  echo "cancel of a missing id should fail" >&2
  exit 1
fi
if "$F" in 2 blorps hello >/dev/null 2>&1; then
  echo "unknown unit should fail" >&2
  exit 1
fi
if "$F" not-a-time something >/dev/null 2>&1; then
  echo "unparsed time should fail" >&2
  exit 1
fi

"$F" at 23:59 parser check >/dev/null
"$F" list | grep -q 'parser check'
"$F" tomorrow 09:00 morning log >/dev/null
"$F" list | grep -q 'morning log'
id=$("$F" list | awk '/morning log/{print $1}' | tr -d '#')
"$F" cancel "$id" | grep -q cancelled
if "$F" list | grep -q 'morning log'; then
  echo "cancel didn't remove the reminder" >&2
  exit 1
fi

echo "ok"
