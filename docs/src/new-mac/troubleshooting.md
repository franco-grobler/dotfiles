# Troubleshooting

## `flake does not provide attribute darwinConfigurations.<name>`

The hostname has no matching host file. Run `just nix-target` to see what this
machine resolves to. Usually the Mac renamed itself (`MacBook-Pro`, or `…-2`
after a clash on the network) and the host file is fine; switch once with the
right name and the switch pins it back:

```bash
NIXNAME=Francos-MacBook-Pro just nix-switch
```

If the Mac really has a new name, rename the host file instead.

## `Unexpected files in /etc`

Expected on a Mac for a new username. See
[Bootstrap](bootstrap.md#the-first-switch-may-stop-on-etcnixnixcustomconf).

## `Too many authentication failures` over SSH

The agent is offering every key. Run `just ssh-keys` so each host gets its own
key, and check that the host is listed as a URL on its 1Password SSH Key item
(or pinned in `dotfiles.ssh.keys`).

## Commit signing fails with `No such file or directory`

`op-ssh-sign` was not found at `/Applications/1Password.app/…`. Move 1Password
to `/Applications`.

## GitHub rate limit while fetching inputs

```bash
just nix-token
```

## Determinate Nix is out of date

`just nix-switch` (or `just nix-upgrade-check`) tells you when an update is
available, but never installs it for you, because upgrading restarts the daemon:

```bash
sudo determinate-nixd upgrade
```

See [Updating Determinate Nix](../determinate-nix.md).
