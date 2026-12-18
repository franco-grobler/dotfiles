# After the first switch

Open a new terminal (Ghostty is installed now). `just` and the rest of the
toolchain are on `PATH` from here on.

## SSH keys

The 1Password agent offers every key it has, and servers give up after about six
attempts ("Too many authentication failures"), so each host gets one key. This
recipe writes the public half of every SSH Key item in 1Password to
`~/.ssh/<host>/key.pub`, once for each URL on the item, and ssh offers only that
key to the host:

```bash
just ssh-keys
```

Run it again whenever you add a key. Only public keys are written to disk; the
private keys stay in 1Password.

Each profile can steer it with two settings (see `nix/modules/home/core/ssh/`):

- `dotfiles.ssh.keys` pins a host to a key, for a host two items claim or an
  alias no item lists (the work profile pins `github.com` and
  `github.com-personal`).
- `dotfiles.ssh.ignore` skips items (by title or id) or hosts.

If two keys claim a host and neither setting settles it, the recipe leaves that
host alone, names both items and exits with an error.

Check that it works, then point the repo at Forgejo, the canonical remote. It
was cloned from the GitHub mirror, which Forgejo overwrites on every push, so
nothing should be pushed there:

```bash
ssh -T git@github.com
ssh -T git@git.apps.lab.bamboo.grobler.fyi
git -C ~/dotfiles remote set-url origin ssh://git@git.apps.lab.bamboo.grobler.fyi/franco-grobler/dotfiles.git
git -C ~/dotfiles fetch origin
```

Forgejo is only reachable from the homelab network or over its VPN. If the
Forgejo check fails with too many authentication failures, the key's 1Password
item is missing the host as a URL; add it and run `just ssh-keys` again.

## Git hooks

Entering the repo loads the dev shell through direnv, and the dev shell installs
the prek hooks:

```bash
cd ~/dotfiles
direnv allow
```

## Claude Code

```bash
just claude-setup # registers the figma-desktop MCP server
```

## Check commit signing

```bash
git commit --allow-empty -m "test signing" && git log --show-signature -1
git reset --hard HEAD~1
```

If the commit fails with `No such file or directory`, 1Password is not in
`/Applications`. See [Before you
start](prerequisites.md#5-install-and-set-up-1password).
