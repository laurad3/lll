#!/usr/bin/env bash
# Claude Code PreToolUse hook (matcher: Bash).
# Stops Claude from committing to or pushing to `main`, the branch that deploys
# the site. You can still do both yourself from your own terminal.
#
# Claude Code sends the tool call as JSON on stdin. Exit code 2 blocks the
# call, and whatever we print to stderr is shown to Claude as the reason.

input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty')
current_branch=$(git -C "${cwd:-.}" symbolic-ref --short HEAD 2>/dev/null)

block() {
  echo "Blocked by .claude/hooks/protect-main.sh: $1" >&2
  echo "main deploys the site. Work on 'development' and let the user commit, merge or push to main themselves." >&2
  exit 2
}

# A git command, optionally with `-C <dir>`, followed by a subcommand.
git_cmd='git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+'

# --- Commits -----------------------------------------------------------------
# These subcommands all add commits to the current branch.
creates_commit="${git_cmd}(commit|merge|cherry-pick|revert|am|rebase|pull)([[:space:]]|$)"

if printf '%s' "$cmd" | grep -Eq "$creates_commit"; then
  if [ "$current_branch" = "main" ]; then
    block "you are on main, and this command would add commits to it."
  fi
  # Catch switching to main in the same command, e.g. `git switch main && git merge development`.
  if printf '%s' "$cmd" | grep -Eq "${git_cmd}(checkout|switch)[[:space:]]+main([[:space:]]|$|[;&|])"; then
    block "this command switches to main and then adds commits to it."
  fi
fi

# --- Pushes ------------------------------------------------------------------
# Find every `git push ...` (it may be part of a chain like `a && git push`).
while IFS= read -r segment; do
  [ -z "$segment" ] && continue
  read -r -a args <<< "${segment#*push}"   # everything after `push`, as words

  positional=()
  for arg in "${args[@]}"; do
    case "$arg" in
      --all|--mirror) block "'git push $arg' would push main too." ;;
      -*) ;;                         # other flags (-u, --force, ...) are fine
      *) positional+=("$arg") ;;     # remote name or refspec
    esac
  done

  # positional[0] is the remote (e.g. origin); the rest are refspecs.
  if [ "${#positional[@]}" -le 1 ]; then
    # No branch named: git pushes the current branch.
    [ "$current_branch" = "main" ] && block "you are on main, so a plain 'git push' pushes main."
  else
    for ref in "${positional[@]:1}"; do
      dest="${ref##*:}"              # for src:dest, the destination is after the colon
      dest="${dest#+}"               # strip a force '+'
      dest="${dest#refs/heads/}"
      if [ "$dest" = "main" ] || { [ "$dest" = "HEAD" ] && [ "$current_branch" = "main" ]; }; then
        block "'$ref' pushes to main."
      fi
    done
  fi
done < <(printf '%s\n' "$cmd" | grep -oE "${git_cmd}push([^;&|]*)")

exit 0
