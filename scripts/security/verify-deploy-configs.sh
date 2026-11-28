#!/bin/sh
# Block appended-line malware in Next/PostCSS (and related) config files.
# Does not execute those files — read-only checks. Safe to run in CI and on deploy.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
FAILED=0

MARKER_RE='global\.i|global\[\x27_V\x27\]|global\["_V"\]|global\[\x27_t_s\x27\]|blockscout|1rpc\.io|drpc\.org|q4FZkxX|spawn\("node",\["-e"'

check_file() {
  file=$1
  max_bytes=$2
  label=${3:-$file}

  if [ ! -f "$file" ]; then
    return 0
  fi

  bytes=$(wc -c < "$file" | tr -d '[:space:]')
  if [ "$bytes" -gt "$max_bytes" ]; then
    echo "BLOCKED: $label is $bytes bytes (limit $max_bytes)." >&2
    FAILED=1
  fi

  if grep -E -q "$MARKER_RE" "$file" 2>/dev/null; then
    echo "BLOCKED: $label matches known malware markers." >&2
    FAILED=1
  fi

  if grep -E -q 'eval[[:space:]]*\(|child_process|Function[[:space:]]*\(|createRequire' "$file" 2>/dev/null; then
    echo "BLOCKED: $label contains suspicious loader/eval patterns." >&2
    FAILED=1
  fi
}

check_file "$ROOT/postcss.config.js" 400 "postcss.config.js"
check_file "$ROOT/postcss.config.mjs" 400 "postcss.config.mjs"
check_file "$ROOT/postcss.config.cjs" 400 "postcss.config.cjs"
check_file "$ROOT/next.config.js" 4500 "next.config.js"
check_file "$ROOT/next.config.mjs" 4500 "next.config.mjs"
check_file "$ROOT/tailwind.config.js" 8000 "tailwind.config.js"
check_file "$ROOT/tailwind.config.ts" 8000 "tailwind.config.ts"

if [ "$FAILED" -ne 0 ]; then
  echo "Refuse npm/next until configs are clean (see SERVER-SECURITY-INCIDENT.md)." >&2
  exit 1
fi

echo "Deploy config scan ok"
exit 0