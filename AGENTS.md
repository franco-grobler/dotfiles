# Agent notes

Public dotfiles: a Nix flake in `nix/` for three Macs and one NixOS machine,
plus a Neovim config in `nvim/`. Read `nix/README.md` before adding, moving or
renaming a module: names come from file paths.

## Where a change goes

- **`home/profile/personal`, `darwin/profile/personal`**: anything that touches
  the homelab (`*.lab.bamboo.grobler.fyi`), personal accounts or personal apps.
  The work Mac (`CSLGPKPMH9Y4X`) must keep working away from the homelab, and
  its company may manage it. Everything outside a profile reaches it.
- **A new module** also has to be listed in its group's `default.nix` or in a
  profile, and `git add`ed: the flake only sees tracked files.
- **Live files**: `nvim/`, Claude Code's `settings.json` and global `CLAUDE.md`,
  and opencode's `*.json*` are symlinked from this working copy, so an edit
  takes effect without a switch.

## Checking a change

1. `just format`.
2. `just nix-build` builds this machine. It is done when this passes.
3. If the change is outside a single host or profile, evaluate the others too:
   - `nix eval --raw ./nix#darwinConfigurations.<host>.system.drvPath`
   - `nix eval --raw ./nix#nixosConfigurations.nixos-x8664.config.system.build.toplevel.drvPath`

Commit from the dev shell (`nix develop ./nix --command git commit`), which has
the tools the hooks call.

## Left to the user

Prepare these and hand over the command: `git push` in any form,
`just nix-switch`, `just nix-update` (it commits), `just nix-bootstrap` and
`just nix-token`.

## Conventions

- Work on a branch from `main`. PRs are squash-merged, and every merge publishes
  a release whose version and notes come from the conventional commit title.
- The remote is Forgejo, so use `fj` where you would use `gh`.
- Secrets are `op://` references, read where they are used. The repo is public:
  keep values out of files, commits and output.
- Comments say why, for whoever edits the line next.
