Git push rejected (non-fast-forward): How to fix safely

If you see this error:

  ! [rejected] main -> main (non-fast-forward)
  error: failed to push some refs
  hint: Updates were rejected because the tip of your current branch is behind its remote counterpart.

It means there are commits on GitHub (origin/main) that you don’t have locally. You need to integrate them first, then push.

Quick fix using the helper script

1) Ensure you’re on main and have committed your work.
2) Run the helper script:

   ./scripts/git_sync.sh

   What it does:
   - git fetch --prune origin
   - git rebase origin/main
   - If clean, git push -u origin main
   - If your tree is dirty, it auto-stashes and reapplies after rebase

3) If there are conflicts, follow the on-screen instructions:
   - Resolve conflicts in your editor
   - git add <resolved files>
   - git rebase --continue
   - Finally, run: git push -u origin main

Manual commands (if you prefer)

- Fetch and rebase (recommended):

   git fetch origin
   git rebase origin/main

- If conflicts happen, resolve them, then:

   git add <files>
   git rebase --continue

- Push when done:

   git push -u origin main

If rebase is complicated

- You can back out and try merging instead:

   git rebase --abort
   git pull --no-rebase --no-ff origin main

- Or, if you know what you’re doing and rewrote history locally, you can push with lease (be careful):

   git push --force-with-lease -u origin main

Jupyter notebooks (.ipynb) conflict tips

- Notebooks can be harder to merge. Consider installing nbdime:

   pip install nbdime
   nbdime config-git --enable

- Then, diffs and merges will be more readable.

Common pitfalls

- Uncommitted changes: commit or stash before syncing.
- Wrong branch: ensure you’re on main (git checkout main).
- Remote not set: add it with git remote add origin <repo-url>.

Troubleshooting

- See what changed remotely:

   git log --oneline --graph --decorate origin/main..HEAD

- See what you’re missing:

   git log --oneline --graph --decorate HEAD..origin/main

This repository includes scripts/git_sync.sh to streamline the safe sync workflow.