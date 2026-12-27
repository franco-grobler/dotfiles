# The work MacBook

The work Mac follows the same steps as any other Mac. This page covers only what
is different.

## What it gets

`nix/modules/darwin/hosts/CSLGPKPMH9Y4X.nix`:

- **Account**: `franco.grobler`. The personal hosts use `francogrobler` (Air)
  and `franco-grobler` (Pro).
- **Home modules**: `base`, `dev`, `terminal`, `monitor`, `work`. It leaves out
  the personal identity.
- **System modules**: `base` and `work`. `darwin/profile/work/default.nix` adds
  its brews and casks on top of the baseline in `darwin/homebrew.nix`.
- **No App Store apps**: the App Store is disabled on this Mac, so `mas` and
  every `masApps` entry live in `darwin/profile/personal/default.nix`. Use a
  cask instead where one exists. The WireGuard CLI (`wg`, `wg-quick`) still
  comes from nix on every host.

`nix/modules/home/profile/work/default.nix` adds:

- the Cloudsmiths commit email and its own SSH signing key, which is also the
  github.com auth key;
- `google-cloud-sdk`, `kubectl`, `kubelogin` and `kubernetes-helm`;
- an empty `dotfiles.sessions`, for work tmuxinator layouts still to be added.

## Checklist

### In the repo

- [x] Name the host file after the Mac's `LocalHostName` (`CSLGPKPMH9Y4X`).
- [x] Add `darwin/profile/work/default.nix` and import it from the host.
- [ ] Push the branch you will check out on the work Mac.

### On the machine

- [ ] `whoami` prints `franco.grobler`.
- [ ] `scutil --get LocalHostName` prints `CSLGPKPMH9Y4X`.
- [ ] Determinate Nix and Homebrew are installed.
- [ ] 1Password is in `/Applications` with the SSH agent and CLI integration on.
- [ ] The work signing key (the public key in `profile/work/default.nix`) and
  the personal one (`profile/personal/identity.toml`) are in the **Private**
  vault, or their vault is added to `dotfiles.ssh.vaults` in
  `profile/work/default.nix`.
- [ ] The repo is cloned to `~/dotfiles`.
- [ ] [Bootstrap](bootstrap.md), then add this Mac's `nix.custom.conf` hash and
  run it again.
- [ ] [After the first switch](after-switch.md): `just ssh-keys`, switch the
  remote to SSH, `direnv allow`, `just claude-setup`.

## Leftover homelab lines in `~/.npmrc`

Earlier versions of this config pointed npm at the homelab on every Mac. A
switch no longer adds those lines, but it does not remove them either, and the
leftover `_authToken` line stops npm from loading the file. If the work Mac was
ever switched before this changed, run once:

```bash
sed -i.bak -e '/bamboo\.grobler\.fyi/d' -e '/Lab package proxy/d' \
  -e '/^; Bypass for one command: npm_config_registry/d' ~/.npmrc
```

If the Mac had a work `registry=` line before that, add it back by hand: the old
activation script replaced it. Restart colima to drop the Docker Hub mirror, and
open a new shell (restart tmux too) to drop the old variables.

## Apps already installed

Work Macs often come with Slack, Chrome or 1Password already in `/Applications`.
The casks install into `~/Applications` (`caskArgs.appdir`), so you can end up
with two copies. Remove the old copies from `/Applications` before the switch
(but not 1Password), or remove the duplicates afterwards.

1Password has to stay in `/Applications`; its cask installs there, not in
`~/Applications`. See [Before you
start](prerequisites.md#5-install-and-set-up-1password).
