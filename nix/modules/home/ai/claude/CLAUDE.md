# Worktrees and clones

Worktrunk (`wt`) owns every worktree on this machine: it puts each one beside
its repo, links the `.env` files into it and starts its tmux session.

- **New worktree, in any repo:** the `worktrunk:wt-switch-create` skill, or
  `wt -C <repo> switch --create <branch> --no-cd --format=json`, which prints
  the path. Leave out `--create` for a branch that exists. This is for subagents
  too: pass it on in their prompt.
- **Cloning a repo to work in:** `wt-clone -S [-b BRANCH] URL DIR`, with `DIR`
  beside the related repos in `~/Code/<group>/`. Always pass `-S`: it skips the
  tmux sessions, which are for the user's own clones.
- **Removing one you made:** `wt remove <branch>`, once its work is merged or
  the user says so.
- **Anything else about `wt`:** the `worktrunk:worktrunk` skill.

These write outside the working directory, so run them outside the sandbox.

Use these in place of `git worktree add`, and keep them out of the scratchpad:
`/private/tmp` is cleared, and unpushed work goes with it. The scratchpad is
still the place for throwaway test repos and for reading someone else's source.
