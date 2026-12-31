# Before you start

The flake handles almost everything, but a few things have to be on the machine
before it can run, and nix-darwin will not install them.

## 1. The machine needs a host file

Each Mac is a file in `nix/modules/darwin/hosts/`, and **the file's name is the
configuration name**. `_scripts/set_nix_envs.sh` picks the configuration from
the Mac's own hostname:

```bash
scutil --get LocalHostName
```

Setup Assistant usually names a Mac after the account (`Francos-MacBook-Pro`),
but it can just as easily come up as `MacBook-Pro`, or as `…-2` if another Mac
on the network already uses the name. If it does not match the host file, set it
before bootstrapping:

```bash
sudo scutil --set LocalHostName Francos-MacBook-Pro
```

From then on every switch pins it to the host file's name
(`darwin/system/host-name.nix`). If no host file matches at all, add one (see
[Adding a host](#adding-a-host)), or override the lookup for each command with
`NIXNAME=<host> just …`.

macOS can still add a number later (`…-2`), when it sees the name taken on the
network. The script then uses the host file without the number and says so, and
the next switch puts the name back. A second Mac that really is `…-2` needs a
host file of its own first, or it gets the other Mac's configuration.

## 2. The account name must match

The host declares its user in `dotfiles.users`, and nix-darwin manages that
account. Check that `whoami` returns the same name:

| Host                  | Account          |
| --------------------- | ---------------- |
| `Francos-MacBook-Pro` | `franco-grobler` |
| `Francos-MacBook-Air` | `francogrobler`  |
| `CSLGPKPMH9Y4X`       | `franco.grobler` |

## 3. Install Determinate Nix

`darwin/system/nix-daemon.nix` sets `nix.enable = false`: Determinate owns the
daemon and `/etc/nix/nix.conf`, and nix-darwin only manages
`/etc/nix/nix.custom.conf`. Install it with the [Determinate
installer](https://docs.determinate.systems/), then open a new shell and check
that `nix --version` works.

## 4. Install Homebrew

nix-darwin's `homebrew` module drives `brew` but does not install it. Install it
from [brew.sh](https://brew.sh).

On a personal Mac, sign in to the **App Store** as well:
`profile/personal/default.nix` installs App Store apps through `mas`, which
needs a signed-in account. The work Mac has the App Store disabled, so nothing
it gets comes from there.

## 5. Install and set up 1Password

1Password stores every secret: the SSH agent, git commit signing (`op-ssh-sign`)
and `op read`. Before bootstrapping:

1. Install the 1Password app **into `/Applications`**. Git's signer is hardcoded
   to `/Applications/1Password.app/Contents/MacOS/op-ssh-sign`
   (`nix/modules/home/vcs/git.nix`). The `1password` cask installs there too
   (unlike the other casks, which go to `~/Applications`), but install it by
   hand first so you can set it up before the switch.
2. Sign in to every account you need.
3. In **Settings → Developer**, turn on **Use the SSH agent** and **Integrate
   with 1Password CLI**.
4. Make sure the host's SSH keys are in a vault the agent serves.
   `dotfiles.ssh.vaults` sets which: **Private** on every machine, plus
   **Homelab** on the personal ones.

## 6. Clone the repo to `~/dotfiles`

`dotfiles.root` defaults to `~/dotfiles`. Neovim, Claude and colima configs
symlink back into the working copy, so the clone has to be there.

The canonical repo is on the homelab Forgejo; GitHub is a push mirror of it, so
it has whatever `main` had at the last push. SSH is not set up yet, and the
mirror is public and reachable from anywhere, so clone it over HTTPS:

```bash
git clone https://github.com/franco-grobler/dotfiles.git ~/dotfiles
```

Point the remote back at Forgejo [after the first
switch](after-switch.md#ssh-keys). Do not push to the mirror: the next push from
Forgejo overwrites it.

## Adding a host

A new Mac is one file. Copy the closest existing host in
`nix/modules/darwin/hosts/`, name it after the machine's `LocalHostName`, and
change `dotfiles.users` and the module list. `configurations.nix` picks it up,
and `home-configurations.nix` derives a stand-alone
`homeConfigurations."<user>@<host>"` from it.

Outside the host file:

- **`nix.custom.conf` hash**: only for a new username. The installer writes the
  same file for the same account, so a Mac for `francogrobler` reuses the
  existing hash (see
  [Bootstrap](bootstrap.md#the-first-switch-may-stop-on-etcnixnixcustomconf)).
- **The host tables**: `docs/src/introduction.md`, `nix/README.md` and the
  account table above.

When a Mac replaces another, keep the old host file until the old Mac is handed
off, so it can still switch. See [Replacing a Mac](replacing.md).
