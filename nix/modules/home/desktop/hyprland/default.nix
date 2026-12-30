# Hyprland configuration, Omarchy-style on Nix. The settings are in hyprland.lua.
#
# The compositor binary itself is installed by the NixOS module
# (nixos/desktop/hyprland.nix); `package = null` here stops home-manager from
# pulling in a second copy that would disagree with the session file.
{ pkgs, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    xwayland.enable = true;
    systemd.variables = [ "--all" ];
    # The only format Hyprland reads since 0.57. With a hyprland.conf it starts
    # on its stock config instead, without an error.
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };

  home.packages = with pkgs; [
    brightnessctl
    clipse
    grim
    hyprpicker
    hyprshot
    hyprsunset
    playerctl
    slurp
    swayosd
    wl-clip-persist
    wl-clipboard
    xrdb
  ];
}
