# The web stack: TypeScript and JavaScript, the markup and styling servers
# that come with them, and the framework servers on top.
#
# One file rather than a typescript/web split, because the oxc tools at the
# bottom lint and format all of it -- ts, js, json, css, html and markdown
# alike -- so splitting only puts the toolchain in a different file from the
# languages it serves.
{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    nodejs

    # TypeScript.
    vtsls

    # html, cssls, jsonls and eslint -- four servers in one derivation.
    vscode-langservers-extracted

    tailwindcss-language-server
    vue-language-server
    astro-language-server

    # The oxc toolchain: oxlint replaces eslint's linting, oxfmt replaces
    # prettier everywhere except .astro (oxc-project/oxc#19715, which is why
    # nvim/lua/plugins/lang/astro.lua still reaches for a project-local
    # prettier).
    #
    # oxc ships weekly and nixpkgs trails it further than anything else in
    # this config -- check these two first when a bug looks like one that was
    # already fixed upstream.
    oxlint
    oxfmt

    # The debugger. LazyVim runs it by the name Mason gives it.
    (runCommand "js-debug-adapter" { } ''
      mkdir -p $out/bin
      ln -s ${lib.getExe' vscode-js-debug "js-debug"} $out/bin/js-debug-adapter
    '')
  ];
}
