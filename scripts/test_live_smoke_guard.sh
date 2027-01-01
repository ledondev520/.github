#!/usr/bin/env bash
set -euo pipefail

run_guard() {
  local log=$1
  if grep -qE 'no tests ran' "$log"; then
    return 1
  fi
  local skipped_only
  skipped_only=$(grep -E '^[=[:space:]]*[0-9]+ skipped([[:space:]]|$)' "$log" || true)
  if [ -n "$skipped_only" ] && ! grep -qE '^[=[:space:]]*[0-9]+ (passed|failed|error)([,:[:space:]]|$)' "$log"; then
    return 1
  fi
}

assert_guard_fails() {
  local name=$1 output=$2 file
  file=$(mktemp)
  printf '%s\n' "$output" > "$file"
  if run_guard "$file"; then
    echo "$name: expected failure, got pass" >&2
    rm -f "$file"
    exit 1
  fi
  echo "$name: fail as expected"
  rm -f "$file"
}

assert_guard_passes() {
  local name=$1 output=$2 file
  file=$(mktemp)
  printf '%s\n' "$output" > "$file"
  if ! run_guard "$file"; then
    echo "$name: expected pass, got failure" >&2
    rm -f "$file"
    exit 1
  fi
  echo "$name: pass as expected"
  rm -f "$file"
}

assert_guard_fails 'all skipped with -q' '3 skipped in 0.01s'
assert_guard_fails 'all skipped with verbose summary' '===== 3 skipped in 0.02s ====='
assert_guard_passes 'one passed plus skipped tests' '1 passed, 2 skipped in 0.03s'
assert_guard_passes 'skipped word in diagnostic output' $'test output mentions 3 skipped\n1 passed in 0.01s'
echo 'live_smoke_guard: ok'
