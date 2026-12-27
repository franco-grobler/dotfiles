# Lua -- also the language this whole Neovim config is written in.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    lua-language-server
    stylua
  ];
}
