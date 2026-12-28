# LaTeX. nvim/lua/config/options.lua picks the previewer, and the compiler:
# tectonic, which downloads the packages a document needs, unless the project's
# shell brings latexmk.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    texlab
    tex-fmt
    tectonic
  ];
}
