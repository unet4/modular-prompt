#!/usr/bin/env bash
# Git branch segment. Every lookup is guarded so non-repo shells stay quiet.

prompt_git_branch() {
  local dir="${1:-$PWD}"
  local branch=''
  command -v git >/dev/null 2>&1 || return 0
  branch="$(git -C "$dir" symbolic-ref --quiet --short HEAD 2>/dev/null)" || branch=''
  if [ -z "$branch" ]; then
    branch="$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)" || return 0
  fi
  [ -n "$branch" ] || return 0
  printf '%s' "$branch"
}

prompt_git_dirty() {
  local dir="${1:-$PWD}"
  command -v git >/dev/null 2>&1 || return 1
  git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1
  [ -n "$(git -C "$dir" status --porcelain 2>/dev/null)" ]
}

prompt_git_segment() {
  local dir="${1:-$PWD}"
  local branch limit mark=''
  branch="$(prompt_git_branch "$dir")" || return 0
  [ -n "$branch" ] || return 0
  limit="${PROMPT_MAX_BRANCH:-24}"
  if [ "${#branch}" -gt "$limit" ]; then
    branch="${branch:0:$((limit - 3))}..."
  fi
  if prompt_git_dirty "$dir"; then
    mark='*'
  fi
  printf '%s%s%s%s' "$(prompt_color yellow)" "$branch" "$mark" "$(prompt_reset)"
}
