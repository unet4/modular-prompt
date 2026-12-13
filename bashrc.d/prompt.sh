#!/usr/bin/env bash
# Entry point for the modular prompt. Source this file from .bashrc.

PROMPT_ROOT="${PROMPT_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

# shellcheck source=../lib/config.sh
. "$PROMPT_ROOT/lib/config.sh"
# shellcheck source=../lib/segments.sh
. "$PROMPT_ROOT/lib/segments.sh"
# shellcheck source=../lib/git.sh
. "$PROMPT_ROOT/lib/git.sh"

prompt_defaults() {
  PROMPT_THEME="${PROMPT_THEME:-default}"
  PROMPT_SEPARATOR="${PROMPT_SEPARATOR:- | }"
  PROMPT_SHOW_EXIT="${PROMPT_SHOW_EXIT:-true}"
  PROMPT_SHOW_GIT="${PROMPT_SHOW_GIT:-true}"
  PROMPT_MAX_BRANCH="${PROMPT_MAX_BRANCH:-24}"
}

prompt_build() {
  local code="${1:-0}"
  local parts=()
  local gitpart=''
  parts+=("$(prompt_user_segment)")
  parts+=("$(prompt_path_segment "$PWD")")
  if [ "$PROMPT_SHOW_GIT" = "true" ]; then
    gitpart="$(prompt_git_segment "$PWD")"
    [ -n "$gitpart" ] && parts+=("$gitpart")
  fi
  if [ "$PROMPT_SHOW_EXIT" = "true" ]; then
    parts+=("$(prompt_exit_segment "$code")")
  fi
  PS1="$(prompt_join "$PROMPT_SEPARATOR" "${parts[@]}") \$ "
}

prompt_hook() {
  local code=$?
  prompt_build "$code"
}

prompt_defaults
prompt_config_load "$PROMPT_ROOT/config/prompt.yaml" || true
PROMPT_COMMAND="prompt_hook${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
