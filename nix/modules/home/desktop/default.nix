# Linux graphical session: Hyprland and everything that hangs off it. Never
# imported on darwin.
{ features, ... }:
{
  imports = with features; [
    hyprland
    waybar
    walker
    mako
    hyprlock
    hypridle
    hyprpaper
    omarchy
    theme
    pointer
    xresources
    gui-apps
    alacritty
    browsers
  ];
}
