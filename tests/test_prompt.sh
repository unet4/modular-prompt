#!/usr/bin/env bash
# Smoke tests for the prompt segments and the YAML reader.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/segments.sh
. "$ROOT/lib/segments.sh"
# shellcheck source=../lib/git.sh
. "$ROOT/lib/git.sh"
# shellcheck source=../lib/config.sh
. "$ROOT/lib/config.sh"

failures=0
checks=0

assert_eq() {
  local expected="$1" actual="$2" label="$3"
  checks=$((checks + 1))
  if [ "$expected" != "$actual" ]; then
    failures=$((failures + 1))
    printf 'FAIL %s: expected [%s] got [%s]\n' "$label" "$expected" "$actual"
  fi
}

assert_contains() {
  local needle="$1" haystack="$2" label="$3"
  checks=$((checks + 1))
  case "$haystack" in
    *"$needle"*) ;;
    *)
      failures=$((failures + 1))
      printf 'FAIL %s: missing [%s]\n' "$label" "$needle"
      ;;
  esac
}

assert_empty() {
  local value="$1" label="$2"
  checks=$((checks + 1))
  if [ -n "$value" ]; then
    failures=$((failures + 1))
    printf 'FAIL %s: expected empty, got [%s]\n' "$label" "$value"
  fi
}

assert_eq "a | b" "$(prompt_join ' | ' a '' b)" "join skips empty pieces"
assert_eq "" "$(prompt_join ' | ' '' '')" "join with no pieces"
assert_contains "ok" "$(prompt_exit_segment 0)" "zero exit renders ok"
assert_contains "127" "$(prompt_exit_segment 127)" "non-zero exit renders code"

HOME=/home/tester
assert_contains "~" "$(prompt_path_segment /home/tester/work)" "home shortened"
assert_eq "~" "$(prompt_path_segment /home/tester)" "home alone shortened"

tmp="$(mktemp -d)"
assert_empty "$(prompt_git_branch "$tmp")" "no branch outside a repo"
rm -rf "$tmp"

cfg="$(mktemp)"
cat > "$cfg" <<'YAML'
# sample configuration
separator: " :: "
show_git: false
unknown_key: ignored
YAML
PROMPT_SEPARATOR=""
PROMPT_SHOW_GIT=""
prompt_config_load "$cfg"
assert_eq " :: " "$PROMPT_SEPARATOR" "separator parsed"
assert_eq "false" "$PROMPT_SHOW_GIT" "boolean flag parsed"
rm -f "$cfg"

checks=$((checks + 1))
if prompt_config_load "$ROOT/config/missing.yaml"; then
  failures=$((failures + 1))
  printf 'FAIL missing config file should fail softly\n'
fi

if [ "$failures" -ne 0 ]; then
  printf '%d/%d checks failed\n' "$failures" "$checks"
  exit 1
fi
printf 'all %d checks passed\n' "$checks"
