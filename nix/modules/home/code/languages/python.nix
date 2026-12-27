# Python.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    python314

    # `ty` is the language server, picked in nvim/lua/config/options.lua;
    # ruff covers both lint and format. Both are pre-1.0 Astral tools on a
    # weekly cadence, so nixpkgs trails them by a lot.
    ty
    ruff

    # debugpy-adapter, which nvim-dap-python runs.
    python314Packages.debugpy
  ];
}
