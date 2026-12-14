#!/usr/bin/env bash
# Narrow YAML reader for the prompt settings file.
# It understands flat 'key: value' pairs and '#' comments only.

prompt_config_load() {
  local file="${1:-}"
  local line key value
  [ -n "$file" ] || return 1
  [ -r "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%#*}"
    case "$line" in
      *:*) ;;
      *) continue ;;
    esac
    key="${line%%:*}"
    value="${line#*:}"
    key="$(printf '%s' "$key" | tr -d '[:space:]')"
    value="$(printf '%s' "$value" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    value="${value%\"}"
    value="${value#\"}"
    [ -n "$key" ] || continue
    case "$key" in
      theme) PROMPT_THEME="$value" ;;
      separator) PROMPT_SEPARATOR="$value" ;;
      show_exit) PROMPT_SHOW_EXIT="$value" ;;
      show_git) PROMPT_SHOW_GIT="$value" ;;
      max_branch_len) PROMPT_MAX_BRANCH="$value" ;;
      user_color) PROMPT_USER_COLOR="$value" ;;
      *) : ;;
    esac
  done < "$file"
  return 0
}
