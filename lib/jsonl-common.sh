#!/usr/bin/env bash
# Shared helpers for the jsonl shell tools. Source this file, never run it.
# shellcheck shell=bash

jsonl_die() {
  printf 'jsonl: %s\n' "$1" >&2
  exit "${2:-1}"
}

jsonl_have_file() {
  [ -f "$1" ] && [ -r "$1" ]
}

jsonl_trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

jsonl_field_value() {
  # Pull a top-level string field out of one JSON object without a parser.
  local line="$1"
  local field="$2"
  printf '%s\n' "$line" |
    sed -n "s/.*\"${field}\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p"
}

jsonl_config_get() {
  # Read a flat "key: value" pair from a YAML style config file.
  local file="$1"
  local key="$2"
  local line
  local value
  [ -r "$file" ] || return 0
  while IFS= read -r line; do
    case "$line" in
      ''|'#'*) continue ;;
      "${key}":*)
        value="${line#*:}"
        jsonl_trim "$value"
        return 0
        ;;
    esac
  done < "$file"
  return 0
}

jsonl_stream() {
  # cat stdin when no files are given, otherwise cat each readable file.
  local file
  if [ "$#" -eq 0 ]; then
    cat
    return 0
  fi
  for file in "$@"; do
    jsonl_have_file "$file" || jsonl_die "cannot read ${file}" 2
    cat -- "$file"
  done
}
