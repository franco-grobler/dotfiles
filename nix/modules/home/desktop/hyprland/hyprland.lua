-- Layout follows Omarchy 3.x: autostart, env vars, look and feel, input, window
-- rules and keybindings in one file, so the whole desktop can be reasoned about
-- at once. The theme (Tokyo Night) is in the sibling modules, with the same hex
-- values documented at the top of each.
--
-- https://wiki.hypr.land/configuring/

local terminal = "ghostty"
local browser = "zen-beta --new-window"
local webapp = "google-chrome --new-window --ozone-platform=wayland --app"

-- Use whatever the display reports; override per monitor once you know the
-- output names (`hyprctl monitors`).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Autostart -----------------------------------------------------------------

-- hyprpaper, hypridle and mako are started by their own systemd user units
-- (home-manager, wanted by graphical-session.target), so they must NOT be listed
-- here: a second mako cannot take the org.freedesktop.Notifications bus name and
-- dies on startup. This only covers what has no unit.
hl.on("hyprland.start", function()
  hl.exec_cmd("waybar")
  hl.exec_cmd("hyprsunset")
  hl.exec_cmd("swayosd-server")
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("wl-clip-persist --clipboard regular & clipse -listen")
  hl.exec_cmd("1password --silent")
  -- The Xft settings in xresources/Xresources only reach XWayland apps if
  -- something loads them.
  hl.exec_cmd("xrdb -merge ~/.Xresources")
end)

-- Environment ---------------------------------------------------------------

-- The value is taken literally, with no shell expansion, so nothing here can
-- append to an existing variable. "$XDG_DATA_DIRS:..." exported the dollar sign
-- verbatim once, which emptied Walker, hid every icon and made GTK apps abort on
-- missing gsettings schemas.
--
-- Cursor theme and size belong to pointer.nix and the GTK theme to theme.nix.
-- HiDPI is `scale` in hl.monitor above, never GDK_SCALE: that scales GTK apps a
-- second time on top of the compositor.
hl.env("GDK_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("OZONE_PLATFORM", "wayland")
hl.env(
  "CHROMIUM_FLAGS",
  '"--enable-features=UseOzonePlatform --ozone-platform=wayland --gtk-version=4"'
)
hl.env("EDITOR", "nvim")

-- Look and feel -------------------------------------------------------------

hl.config({
  xwayland = { force_zero_scaling = true },
  -- Don't show the update popup on first launch.
  ecosystem = { no_update_news = true },

  -- Tokyo Night: active #7aa2f7, inactive #3b4261.
  general = {
    gaps_in = 5,
    gaps_out = 10,
    border_size = 2,
    col = {
      active_border = "rgba(7aa2f7aa)",
      inactive_border = "rgba(3b4261aa)",
    },
    resize_on_border = false,
    allow_tearing = false,
    layout = "dwindle",
  },

  decoration = {
    rounding = 8,
    shadow = { enabled = false },
    blur = { enabled = true, size = 5, passes = 2, vibrancy = 0.1696 },
  },

  animations = { enabled = true },
  dwindle = { preserve_split = true, force_split = 2 },
  master = { new_status = "master" },

  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    force_default_wallpaper = 0,
  },

  input = {
    kb_layout = "us",
    kb_options = "compose:caps",
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = { natural_scroll = true },
  },
})

hl.curve(
  "easeOutQuint",
  { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } }
)
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve(
  "almostLinear",
  { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } }
)
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

local function animate(leaf, speed, bezier, style)
  hl.animation({
    leaf = leaf,
    enabled = true,
    speed = speed,
    bezier = bezier,
    style = style,
  })
end
animate("global", 10, "default")
animate("border", 5.39, "easeOutQuint")
animate("windows", 4.79, "easeOutQuint")
animate("windowsIn", 4.1, "easeOutQuint", "popin 87%")
animate("windowsOut", 1.49, "linear", "popin 87%")
animate("fadeIn", 1.73, "almostLinear")
animate("fadeOut", 1.46, "almostLinear")
animate("fade", 3.03, "quick")
animate("layers", 3.81, "easeOutQuint")
animate("layersIn", 4, "easeOutQuint", "fade")
animate("layersOut", 1.5, "linear", "fade")
animate("fadeLayersIn", 1.79, "almostLinear")
animate("fadeLayersOut", 1.39, "almostLinear")
animate("workspaces", 3, "easeOutQuint", "slide")

-- Trackpad gestures are opt-in, e.g.:
--   hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Window rules --------------------------------------------------------------

local browsers =
  "^(chromium|google-chrome|google-chrome-unstable|zen-beta|firefox)$"

hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Chrome --app windows report as chrome-*-Default; keep them tiled.
hl.window_rule({ match = { class = "^(chromium|google-chrome)$" }, tile = true })
hl.window_rule({
  match = { initial_class = "^(chrome-.*-Default)$" },
  tile = true,
})

-- Settings and pickers float.
hl.window_rule({
  match = { class = "^(org.pulseaudio.pavucontrol|blueman-manager)$" },
  float = true,
})
hl.window_rule({ match = { class = "^(steam)$" }, float = true })
hl.window_rule({
  match = { class = "^(com.libretro.RetroArch)$" },
  fullscreen = true,
})

-- A dash of transparency; opaque where it matters (video, games).
hl.window_rule({ match = { class = ".*" }, opacity = "0.97 0.9" })
hl.window_rule({
  match = { class = browsers, title = ".*[Yy]outube.*" },
  opacity = "1 1",
})
hl.window_rule({ match = { class = browsers }, opacity = "1 0.97" })
hl.window_rule({
  match = { initial_class = "^(chrome-.*-Default)$" },
  opacity = "0.97 0.9",
})
hl.window_rule({
  match = { initial_class = "^(chrome-youtube.*-Default)$" },
  opacity = "1 1",
})
hl.window_rule({
  match = { class = "^(zoom|vlc|org.kde.kdenlive|com.obsproject.Studio)$" },
  opacity = "1 1",
})
hl.window_rule({
  match = { class = "^(com.libretro.RetroArch|steam)$" },
  opacity = "1 1",
})

-- Fix some dragging issues with XWayland.
hl.window_rule({
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

-- The clipboard manager floats and keeps focus.
hl.window_rule({
  match = { class = "(clipse)" },
  float = true,
  size = "622 652",
  stay_focused = true,
})

-- Proper background blur for the launcher and bar.
hl.layer_rule({ match = { namespace = "walker" }, blur = true })
hl.layer_rule({ match = { namespace = "waybar" }, blur = true })

-- Keybindings ---------------------------------------------------------------

-- The description is what omarchy-show-keybindings (Super+?) lists.
local function bind(keys, description, action, opts)
  opts = opts or {}
  opts.description = description
  hl.bind(
    keys,
    type(action) == "string" and hl.dsp.exec_cmd(action) or action,
    opts
  )
end

-- Default apps (Omarchy-style).
bind("SUPER + Return", "Terminal", terminal)
bind("SUPER + F", "Files", "nautilus --new-window")
bind("SUPER + B", "Browser", browser)
bind("SUPER + N", "Neovim", terminal .. " -e nvim")
bind("SUPER + T", "Activity (btop)", terminal .. " -e btop")
bind("SUPER + D", "Docker (lazydocker)", terminal .. " -e lazydocker")
bind("SUPER + slash", "Passwords", "1password")
bind("SUPER + Y", "YouTube", webapp .. "=https://youtube.com/")

-- Launcher and Omarchy menu (both Walker).
bind("SUPER + Space", "Launcher", "walker")
bind("SUPER + ALT + Space", "Omarchy menu", "omarchy-menu")
bind("SUPER + SHIFT + Space", "Toggle the bar", "pkill -SIGUSR1 waybar")
-- Super+?: Super+K would collide with the hjkl focus bind below.
bind("SUPER + SHIFT + slash", "Keybindings", "omarchy-show-keybindings")
bind(
  "CTRL + SUPER + V",
  "Clipboard history",
  "ghostty --class clipse -e clipse"
)

-- Window management.
bind("SUPER + W", "Close window", hl.dsp.window.close())
bind("SUPER + Backspace", "Close window", hl.dsp.window.close())
bind("SUPER + V", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
-- Not Super+J: that is focus down (hjkl, below).
bind("SUPER + E", "Toggle split", hl.dsp.layout("togglesplit"))
bind("SUPER + P", "Pseudo-tile", hl.dsp.window.pseudo())
bind("SUPER + SHIFT + F", "Full screen", hl.dsp.window.fullscreen())

-- Arrows (Omarchy) and hjkl (shell, tmux) both move focus. With Shift, arrows
-- swap windows and hjkl moves them.
for arrow, key in pairs({ left = "H", down = "J", up = "K", right = "L" }) do
  bind(
    "SUPER + " .. arrow,
    "Focus " .. arrow,
    hl.dsp.focus({ direction = arrow })
  )
  bind(
    "SUPER + " .. key,
    "Focus " .. arrow,
    hl.dsp.focus({ direction = arrow })
  )
  bind(
    "SUPER + SHIFT + " .. arrow,
    "Swap " .. arrow,
    hl.dsp.window.swap({ direction = arrow })
  )
  bind(
    "SUPER + SHIFT + " .. key,
    "Move window " .. arrow,
    hl.dsp.window.move({ direction = arrow })
  )
end

-- Workspaces 1-10, the last on 0.
for i = 1, 10 do
  bind("SUPER + " .. i % 10, "Workspace " .. i, hl.dsp.focus({ workspace = i }))
  bind(
    "SUPER + SHIFT + " .. i % 10,
    "Move window to workspace " .. i,
    hl.dsp.window.move({ workspace = i })
  )
end
bind("SUPER + comma", "Previous workspace", hl.dsp.focus({ workspace = "-1" }))
bind("SUPER + period", "Next workspace", hl.dsp.focus({ workspace = "+1" }))
bind(
  "SUPER + mouse_down",
  "Next open workspace",
  hl.dsp.focus({ workspace = "e+1" })
)
bind(
  "SUPER + mouse_up",
  "Previous open workspace",
  hl.dsp.focus({ workspace = "e-1" })
)

-- Resize the active window.
bind(
  "SUPER + minus",
  "Narrower",
  hl.dsp.window.resize({ x = -100, y = 0, relative = true })
)
bind(
  "SUPER + equal",
  "Wider",
  hl.dsp.window.resize({ x = 100, y = 0, relative = true })
)
bind(
  "SUPER + SHIFT + minus",
  "Shorter",
  hl.dsp.window.resize({ x = 0, y = -100, relative = true })
)
bind(
  "SUPER + SHIFT + equal",
  "Taller",
  hl.dsp.window.resize({ x = 0, y = 100, relative = true })
)
bind("SUPER + mouse:272", "Drag window", hl.dsp.window.drag(), { mouse = true })
bind(
  "SUPER + mouse:273",
  "Resize window",
  hl.dsp.window.resize(),
  { mouse = true }
)

-- Floating special workspace (scratchpad).
bind("SUPER + S", "Scratchpad", hl.dsp.workspace.toggle_special("magic"))
bind(
  "SUPER + SHIFT + S",
  "Move window to scratchpad",
  hl.dsp.window.move({ workspace = "special:magic" })
)

-- Session.
bind("SUPER + Escape", "Lock", "hyprlock")
bind("SUPER + SHIFT + Escape", "Exit Hyprland", hl.dsp.exit())
bind("SUPER + CTRL + Escape", "Reboot", "reboot")
bind("SUPER + SHIFT + CTRL + Escape", "Power off", "systemctl poweroff")

-- Screenshots and colour picker.
bind("Print", "Screenshot region", "hyprshot -m region")
bind("SHIFT + Print", "Screenshot window", "hyprshot -m window")
bind("CTRL + Print", "Screenshot output", "hyprshot -m output")
bind("SUPER + Print", "Colour picker", "hyprpicker -a")

-- Media keys, which also work while locked. swayosd-client raises the OSD and
-- sets the volume or brightness in the same call.
local held = { locked = true, repeating = true }
bind(
  "XF86AudioRaiseVolume",
  "Volume up",
  "swayosd-client --output-volume +5",
  held
)
bind(
  "XF86AudioLowerVolume",
  "Volume down",
  "swayosd-client --output-volume -5",
  held
)
bind(
  "XF86MonBrightnessUp",
  "Brightness up",
  "swayosd-client --brightness +5",
  held
)
bind(
  "XF86MonBrightnessDown",
  "Brightness down",
  "swayosd-client --brightness -5",
  held
)

local locked = { locked = true }
bind(
  "XF86AudioMute",
  "Mute",
  "swayosd-client --output-volume mute-toggle",
  locked
)
bind(
  "XF86AudioMicMute",
  "Mute microphone",
  "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
  locked
)
bind("XF86AudioPlay", "Play or pause", "playerctl play-pause", locked)
bind("XF86AudioPause", "Play or pause", "playerctl play-pause", locked)
bind("XF86AudioNext", "Next track", "playerctl next", locked)
bind("XF86AudioPrev", "Previous track", "playerctl previous", locked)
