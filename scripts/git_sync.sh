#!/usr/bin/env bash
set -euo pipefail

# A safe helper to synchronize your local main with origin/main and push changes.
# Usage:
#   ./scripts/git_sync.sh                # fetch + rebase + push
#   ./scripts/git_sync.sh no-push        # fetch + rebase only (do not push)
#   ./scripts/git_sync.sh force-push     # fetch + rebase + force-with-lease push (use only if necessary)
#
# Notes:
# - This script prefers rebase over merge to keep history linear.
# - If your working tree is dirty, it will offer to auto-stash.
# - Resolve conflicts if they occur, then run: git rebase --continue
# - For Jupyter notebooks, consider using nbdime to better view/resolve diffs.

branch="main"
action="push"
if [[ ${1:-} == "no-push" ]]; then
  action="no-push"
elif [[ ${1:-} == "force-push" ]]; then
  action="force-push"
fi

# Ensure we are in a Git repo
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: not inside a git repository." >&2
  exit 1
fi

# Ensure branch exists locally
current_branch=$(git rev-parse --abbrev-ref HEAD)
if [[ "$current_branch" != "$branch" ]]; then
  echo "Switching to $branch (current: $current_branch)";
  git checkout "$branch"
fi

# Check remote
if ! git remote get-url origin >/dev/null 2>&1; then
  echo "Error: remote 'origin' is not configured. Run: git remote add origin <URL>" >&2
  exit 1
fi

echo "Fetching from origin..."
git fetch --prune origin

# Offer to stash if dirty
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Your working tree has uncommitted changes. Creating an auto-stash..."
  git stash push -u -m "auto-stash before git_sync $(date -Iseconds)" || true
  auto_stashed=1
else
  auto_stashed=0
fi

# Rebase onto origin/main
set +e
rebase_output=$(git rebase "origin/$branch" 2>&1)
rebase_status=$?
set -e

if [[ $rebase_status -ne 0 ]]; then
  echo "$rebase_output"
  echo "Rebase encountered conflicts. Please resolve them, then run:"
  echo "  git add <resolved files>"
  echo "  git rebase --continue"
  echo "If you want to abort: git rebase --abort"
  exit $rebase_status
fi

echo "Rebase successful."

# Re-apply stash if created
if [[ $auto_stashed -eq 1 ]]; then
  echo "Applying auto-stash..."
  set +e
  git stash pop || true
  set -e
  echo "If conflicts occurred while applying stash, resolve them and run: git add <files> && git rebase --continue (if in rebase) or commit normally."
fi

if [[ "$action" == "no-push" ]]; then
  echo "Sync complete (no push)."; exit 0
fi

# Push
if [[ "$action" == "force-push" ]]; then
  echo "Pushing with --force-with-lease..."
  git push --force-with-lease -u origin "$branch"
else
  echo "Pushing..."
  git push -u origin "$branch"
fi

echo "Done. Your local $branch is synchronized with origin/$branch."