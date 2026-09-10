#!/usr/bin/env bash
# PreToolUse(Bash) guard: block agent commits that add explanatory code comments.
# Allows functional pragmas, shebangs, and schema/codegen annotations.
# The user's own terminal commits do not pass through this hook.
set -uo pipefail

input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null || true)

[[ "$cmd" == *"git commit"* ]] || exit 0

paths=('*.rb' '*.rake' '*.ru' 'Gemfile' 'Rakefile' '*.erb')
diff=$(git diff --cached --unified=0 -- "${paths[@]}" 2>/dev/null || true)
if [[ "$cmd" =~ commit[[:space:]][^|\&\;]*-[A-Za-z]*a ]]; then
  diff+=$'\n'$(git diff --unified=0 -- "${paths[@]}" 2>/dev/null || true)
fi

offenders=$(printf '%s\n' "$diff" \
  | grep -E '^\+[[:space:]]*(#|<%#|<!--)' \
  | grep -Ev '^\+[[:space:]]*#!' \
  | grep -Ev '^\+[[:space:]]*#[[:space:]]*frozen_string_literal' \
  | grep -Ev '^\+[[:space:]]*#[[:space:]]*rubocop' \
  | grep -Ev '^\+[[:space:]]*#[[:space:]]*(noqa|type:|coding:)' \
  | grep -Ev '^\+[[:space:]]*#\{' \
  | grep -Ev '^\+[[:space:]]*<%#[[:space:]]*locals:' \
  | grep -Ev '^\+[[:space:]]*#[[:space:]]*(==|Table name:|Schema Information|--|\*\*)' \
  || true)

if [[ -n "$offenders" ]]; then
  {
    echo "Blocked by no-code-comments hook: this commit adds explanatory comments."
    echo "Remove these added comment lines (keep only pragmas/shebangs/annotations),"
    echo "or run the commit yourself in the terminal to bypass:"
    printf '%s\n' "$offenders" | sed 's/^+/  + /'
  } >&2
  exit 2
fi
exit 0
