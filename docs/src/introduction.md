# Introduction

This repo configures every machine I use from one nix flake in `nix/`. It uses
the dendritic layout: modules are found by walking the tree, so nothing has to
be listed by hand, and a file's location gives it its name.

| Host                  | Class  | Takes                                                   |
| --------------------- | ------ | ------------------------------------------------------- |
| `Francos-MacBook-Pro` | darwin | base, dev, terminal, monitor, **personal**              |
| `Francos-MacBook-Air` | darwin | same as the Pro; kept until the Air is handed off       |
| `CSLGPKPMH9Y4X`       | darwin | base, dev, terminal, monitor, **work**                  |
| `nixos-x8664`         | nixos  | base, dev, terminal, monitor, **desktop**, **personal** |
| `nixos-generic`       | nixos  | the same, for any x86_64 PC; what the installer ISO has |

This book covers:

- **Setting up a Mac**: what to carry off the old Mac, what to install before
  nix, the bootstrap, the steps that come after the first switch, and what is
  different on the work MacBook.
- **Linux**: the installer ISO that puts this setup on any PC, and reinstalling
  the laptop with an encrypted disk.
- **Reference**: the day-to-day `just` recipes and how the module tree is put
  together.

## Building this book

The dev shell includes `mdbook`, so from the repo root:

```bash
just docs       # serve with live reload on http://localhost:3000
just docs-build # write the static site to docs/book/
```
