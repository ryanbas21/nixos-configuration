# Keybinds (the xmonad translation, see session.nix), the resize
# submap, and the scripts the binds call.
{ ... }:

{
  users.batman.home.nixos =
    { lib, pkgs, ... }:
    let
      inherit (import ./_lua.nix { inherit lib; }) dsp bind bindOpts;
      inherit (import ./_scripts.nix { inherit lib pkgs; }) cycleLayout powerMenu screenshot;
    in
    {
      wayland.windowManager.hyprland.settings = {
        # --- keybinds: the xmonad translation (see module header) ---
        bind = [
          # Launchers (xmonad: M-Return ghostty, M-Space launcher,
          # M-Tab window switcher). Vicinae's daemon is systemd-
          # managed by its own module; `vicinae open` just raises it.
          (bind "SUPER + Return" (dsp ''exec_cmd("ghostty")''))
          (bind "SUPER + Space" (dsp ''exec_cmd("vicinae open")''))
          (bind "SUPER + Tab" (dsp ''exec_cmd("pkill wofi || wofi --show window")''))
          # xmonad had fullscreen on M-f and the browser on M4-f —
          # two different mods. On a single SUPER mod they collide,
          # so fullscreen keeps F and the browser takes B.
          (bind "SUPER + B" (dsp ''exec_cmd("firefox")''))

          # Focus: SUPER+J/K cycle the stack (xmonad focusDown/Up —
          # the master layout's cyclenext/cycleprev), SUPER+M the
          # master; arrows are Hyprland-directional.
          (bind "SUPER + J" (dsp ''layout("cyclenext")''))
          (bind "SUPER + K" (dsp ''layout("cycleprev")''))
          (bind "SUPER + M" (dsp ''layout("focusmaster")''))
          (bind "SUPER + left" (dsp ''focus({ direction = "left" })''))
          (bind "SUPER + right" (dsp ''focus({ direction = "right" })''))
          (bind "SUPER + up" (dsp ''focus({ direction = "up" })''))
          (bind "SUPER + down" (dsp ''focus({ direction = "down" })''))

          # Swap: SUPER+Shift+J/K (xmonad swapDown/Up — directional
          # in the Lua API), SUPER+Shift+period swaps with master
          # (xmonad swapMaster).
          (bind "SUPER + SHIFT + J" (dsp ''window.swap({ direction = "down" })''))
          (bind "SUPER + SHIFT + K" (dsp ''window.swap({ direction = "up" })''))
          (bind "SUPER + SHIFT + period" (dsp ''layout("swapwithmaster")''))
          (bind "SUPER + SHIFT + left" (dsp ''window.move({ direction = "left" })''))
          (bind "SUPER + SHIFT + right" (dsp ''window.move({ direction = "right" })''))
          (bind "SUPER + SHIFT + up" (dsp ''window.move({ direction = "up" })''))
          (bind "SUPER + SHIFT + down" (dsp ''window.move({ direction = "down" })''))

          # Master pane geometry (xmonad Shrink/Expand = M-h/l,
          # IncMasterN = M-,/M-.).
          (bind "SUPER + H" (dsp ''layout("mfact -0.05")''))
          (bind "SUPER + L" (dsp ''layout("mfact +0.05")''))
          (bind "SUPER + comma" (dsp ''layout("addmaster")''))
          (bind "SUPER + period" (dsp ''layout("removemaster")''))

          # Layouts & window state: SUPER+E cycles layouts, SUPER+W
          # tabbed groups, SUPER+F fullscreen (layout-aware, like
          # xmonad's Toggle NBFULL), SUPER+T float (xmonad sink),
          # SUPER+G hides the bar (xmonad ToggleStruts).
          (bind "SUPER + E" (dsp ''exec_cmd("${cycleLayout}")''))
          (bind "SUPER + W" (dsp "group.toggle()"))
          (bind "SUPER + F" (dsp ''window.fullscreen({ mode = "fullscreen" })''))
          (bind "SUPER + T" (dsp ''window.float({ action = "toggle" })''))
          (bind "SUPER + SHIFT + Q" (dsp "window.close()"))
          (bind "SUPER + G" (dsp ''exec_cmd("pkill -SIGUSR1 waybar")''))

          # Workspaces: SUPER+1..0 → 1..10; SUPER+Shift+1..0 moves
          # without following (follow=false, xmonad W.shift);
          # SUPER+[/] cycles existing (xmonad nextWS/prevWS).
          (bind "SUPER + 1" (dsp "focus({ workspace = 1 })"))
          (bind "SUPER + 2" (dsp "focus({ workspace = 2 })"))
          (bind "SUPER + 3" (dsp "focus({ workspace = 3 })"))
          (bind "SUPER + 4" (dsp "focus({ workspace = 4 })"))
          (bind "SUPER + 5" (dsp "focus({ workspace = 5 })"))
          (bind "SUPER + 6" (dsp "focus({ workspace = 6 })"))
          (bind "SUPER + 7" (dsp "focus({ workspace = 7 })"))
          (bind "SUPER + 8" (dsp "focus({ workspace = 8 })"))
          (bind "SUPER + 9" (dsp "focus({ workspace = 9 })"))
          (bind "SUPER + 0" (dsp "focus({ workspace = 10 })"))
          (bind "SUPER + SHIFT + 1" (dsp "window.move({ workspace = 1, follow = false })"))
          (bind "SUPER + SHIFT + 2" (dsp "window.move({ workspace = 2, follow = false })"))
          (bind "SUPER + SHIFT + 3" (dsp "window.move({ workspace = 3, follow = false })"))
          (bind "SUPER + SHIFT + 4" (dsp "window.move({ workspace = 4, follow = false })"))
          (bind "SUPER + SHIFT + 5" (dsp "window.move({ workspace = 5, follow = false })"))
          (bind "SUPER + SHIFT + 6" (dsp "window.move({ workspace = 6, follow = false })"))
          (bind "SUPER + SHIFT + 7" (dsp "window.move({ workspace = 7, follow = false })"))
          (bind "SUPER + SHIFT + 8" (dsp "window.move({ workspace = 8, follow = false })"))
          (bind "SUPER + SHIFT + 9" (dsp "window.move({ workspace = 9, follow = false })"))
          (bind "SUPER + SHIFT + 0" (dsp "window.move({ workspace = 10, follow = false })"))
          (bind "SUPER + bracketleft" (dsp ''focus({ workspace = "e-1" })''))
          (bind "SUPER + bracketright" (dsp ''focus({ workspace = "e+1" })''))
          (bind "SUPER + SHIFT + bracketleft" (dsp ''window.move({ workspace = "e-1", follow = false })''))
          (bind "SUPER + SHIFT + bracketright" (dsp ''window.move({ workspace = "e+1", follow = false })''))

          # Session: SUPER+Shift+R reload (xmonad restart),
          # SUPER+Shift+E exits to SDDM (xmonad quit), SUPER+Shift+X
          # locks (hyprlock — under Hyprland that job belongs to it
          # directly), SUPER+Shift+P power menu.
          (bind "SUPER + SHIFT + R" (dsp ''exec_cmd("hyprctl reload")''))
          (bind "SUPER + SHIFT + E" (dsp "exit()"))
          (bind "SUPER + SHIFT + X" (dsp ''exec_cmd("hyprlock")''))
          (bind "SUPER + SHIFT + P" (dsp ''exec_cmd("${powerMenu}")''))

          # Screenshots (xmonad F12/S-F12 flameshot; grim+slurp are
          # the Wayland equivalents).
          (bind "F12" (dsp ''exec_cmd("${screenshot "region"}")''))
          (bind "SHIFT + F12" (dsp ''exec_cmd("${screenshot "full"}")''))
          (bind "SUPER + Print" (dsp ''exec_cmd("${screenshot "full"}")''))

          # Clipboard history (the rice's M-V menu).
          (bind "SUPER + V" (dsp ''exec_cmd("cliphist list | wofi --dmenu | cliphist decode | wl-copy")''))

          # Workspace cycling on the wheel (the rice).
          (bind "SUPER + mouse_down" (dsp ''focus({ workspace = "e-1" })''))
          (bind "SUPER + mouse_up" (dsp ''focus({ workspace = "e+1" })''))

          # Media/hardware keys: repeating while held and active on
          # the lock screen too. wpctl ships with the pipewire the
          # base module enables (pactl would need the pulseaudio
          # package pulled in just for the CLI).
          (bindOpts "XF86AudioRaiseVolume"
            (dsp ''exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 10%+")'')
            {
              locked = true;
              repeating = true;
            }
          )
          (bindOpts "XF86AudioLowerVolume" (dsp ''exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 10%-")'') {
            locked = true;
            repeating = true;
          })
          (bindOpts "XF86AudioMute" (dsp ''exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'') {
            locked = true;
            repeating = true;
          })
          (bindOpts "XF86AudioMicMute" (dsp ''exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")'') {
            locked = true;
            repeating = true;
          })
          (bindOpts "XF86MonBrightnessUp" (dsp ''exec_cmd("brightnessctl set +10%")'') {
            locked = true;
            repeating = true;
          })
          (bindOpts "XF86MonBrightnessDown" (dsp ''exec_cmd("brightnessctl set 10%-")'') {
            locked = true;
            repeating = true;
          })

          # Move/resize with SUPER + LMB/RMB dragging (xmonad's
          # mod-button1/3 mouseActions).
          (bindOpts "SUPER + mouse:272" (dsp "window.drag()") { mouse = true; })
          (bindOpts "SUPER + mouse:273" (dsp "window.resize()") { mouse = true; })

          # Resize submap entry (xmonad had none — bonus bind).
          (bind "SUPER + R" (dsp ''submap("resize")''))
        ];
      };

      wayland.windowManager.hyprland.# The rice's resize submap. Entry bind (SUPER+R) lives in
      # settings.bind above; home-manager wraps these in
      # hl.define_submap("resize", function() ... end) — binds
      # registered inside only fire while the submap is active,
      # until hl.dsp.submap("reset") returns to the default map.
      submaps.resize.settings = {
        bind = [
          {
            _args = [
              "escape"
              (dsp ''submap("reset")'')
            ];
          }
          {
            _args = [
              "right"
              (dsp "window.resize({ x = 15, y = 0, relative = true })")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "left"
              (dsp "window.resize({ x = -15, y = 0, relative = true })")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "up"
              (dsp "window.resize({ x = 0, y = -15, relative = true })")
              { repeating = true; }
            ];
          }
          {
            _args = [
              "down"
              (dsp "window.resize({ x = 0, y = 15, relative = true })")
              { repeating = true; }
            ];
          }
        ];
      };
    };
}
