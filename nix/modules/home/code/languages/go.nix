# Go: the toolchain settings, the server, and the binaries the editor shells
# out to.
{ config, pkgs, ... }:
{
  programs.go = {
    enable = true;
    env.GOPATH = "${config.xdg.configHome}/.go";
  };

  home.packages = with pkgs; [
    gopls
    gofumpt
    gotools # provides goimports
    golangci-lint

    # templ: the CLI is the generator, the formatter (`templ fmt`) and the
    # language server (`templ lsp`) -- see nvim/lua/plugins/lang/templ.lua.
    templ

    # The debugger nvim-dap-go drives. Its config is next door in dlv/.
    delve
  ];
}
