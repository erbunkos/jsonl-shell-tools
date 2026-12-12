#!/usr/bin/env bash
# Smoke tests for the jsonl shell tools.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

ok() {
  printf 'ok - %s\n' "$1"
}

sample="${TMP}/sample.jsonl"
cat > "$sample" <<'EOF'
{"id":1,"level":"info"}
{"id":2,"level":"warn"}

{"id":3,"level":"info"}
EOF

out="$("${ROOT}/bin/jsonl-count" "$sample")"
[ "$out" = "3" ] || fail "counts non-empty records (got ${out})"
ok "counts non-empty records"

out="$("${ROOT}/bin/jsonl-count" --blank "$sample")"
[ "$out" = "4" ] || fail "counts blank lines with --blank (got ${out})"
ok "counts blank lines with --blank"

out="$("${ROOT}/bin/jsonl-count" --field level "$sample")"
[ "$out" = "3	2" ] || fail "reports distinct field values (got ${out})"
ok "reports distinct field values"

out="$(cat "$sample" | "${ROOT}/bin/jsonl-head" -n 2)"
expected="$(printf '%s\n%s' '{"id":1,"level":"info"}' '{"id":2,"level":"warn"}')"
[ "$out" = "$expected" ] || fail "head prints two records from stdin"
ok "head prints two records from stdin"

out="$("${ROOT}/bin/jsonl-head" --field warn "$sample")"
[ "$out" = '{"id":2,"level":"warn"}' ] || fail "head filters by field"
ok "head filters by field"

out="$("${ROOT}/bin/jsonl-head" -n 1 "$sample")"
[ "$out" = '{"id":1,"level":"info"}' ] || fail "head honours -n"
ok "head honours -n"

printf 'all checks passed\n'
