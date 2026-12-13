#!/usr/bin/env bash
# Segment builders for the modular prompt.

prompt_color() {
  case "$1" in
    red) printf '\001\033[31m\002' ;;
    green) printf '\001\033[32m\002' ;;
    yellow) printf '\001\033[33m\002' ;;
    blue) printf '\001\033[34m\002' ;;
    cyan) printf '\001\033[36m\002' ;;
    *) printf '\001\033[0m\002' ;;
  esac
}

prompt_reset() {
  printf '\001\033[0m\002'
}

prompt_user_segment() {
  local user host
  user="${USER:-$(id -un 2>/dev/null || printf 'user')}"
  host="${HOSTNAME:-$(uname -n 2>/dev/null || printf 'host')}"
  host="${host%%.*}"
  printf '%s%s@%s%s' "$(prompt_color cyan)" "$user" "$host" "$(prompt_reset)"
}

prompt_exit_segment() {
  local code="${1:-0}"
  if [ "$code" -eq 0 ]; then
    printf '%sok%s' "$(prompt_color green)" "$(prompt_reset)"
  else
    printf '%s%d%s' "$(prompt_color red)" "$code" "$(prompt_reset)"
  fi
}

prompt_path_segment() {
  local dir="${1:-$PWD}"
  case "$dir" in
    "$HOME") dir='~' ;;
    "$HOME"/*) dir="~/${dir#"$HOME"/}" ;;
  esac
  if [ "${#dir}" -gt 40 ]; then
    dir="...${dir: -37}"
  fi
  printf '%s%s%s' "$(prompt_color blue)" "$dir" "$(prompt_reset)"
}

prompt_join() {
  local sep="${1:- }"
  shift
  local out=''
  local piece
  for piece in "$@"; do
    [ -n "$piece" ] || continue
    if [ -z "$out" ]; then
      out="$piece"
    else
      out="$out$sep$piece"
    fi
  done
  printf '%s' "$out"
}
