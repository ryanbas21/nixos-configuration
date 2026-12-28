# Hyprland session configuration alongside Plasma.
#
# Design notes, because this file makes two deliberate blends:
#
# 1. KEYBINDS follow the xmonad config in the ryanbas21/dotfiles repo
#    (the historical dotfiles config), not Hyprland defaults — the goal was "hyprland
#    like my xmonad": SUPER as $mainMod (Hyprland's convention;
#    xmonad itself used mod1Mask/ALT, but the chords are identical
#    apart from the modifier, and SUPER leaves Alt free for
#    terminal/editor chords), M-h/l shrink
#    and grow the master split (xmonad Shrink/Expand), M-j/k cycle the
#    stack, M-[/] cycle workspaces, M-S-1..0 move windows without
#    following, media keys on pactl-style tools. Where xmonad has no
#    Hyprland equivalent (Accordion layout) the bind is simply dropped.
#    M-w (xmonad's "Tabbed Simplest") maps to Hyprland *groups*, which
#    are the tabbed-window equivalent.
#
# 2. LOOK follows the summer-day-and-night rice (input
#    summer-day-and-night, everforest dark) — borders, rounding,
#    shadows, waybar/wofi styling. The rice's day/night switch-theme.sh
#    is NOT ported: it live-rewrites VS Code/Obsidian/Firefox state via
#    sed and sqlite3, which fights this repo's declarative setup. The
#    everforest dark variant is baked in statically.
#
# Session daemons (waybar, dunst, hyprpaper, gammastep, hypridle)
# are started by
# an hl.on("hyprland.start") hook, NOT home-manager systemd services:
# HM services bind to graphical-session.target, which also activates
# inside the Plasma session — dunst would fight Plasma's notification
# daemon and gammastep cannot drive KWin at all (see
# time-of-day-gamma.nix for that whole saga). The start hook scopes
# them to Hyprland only. On Hyprland
# gammastep works again — it speaks wlr-gamma-control, which KWin
# refuses to implement but Hyprland does — so this restores the
# 5500/3700 K day/night schedule the Plasma session gets via KWin
# Night Light.
{ ... }:

{
  users.batman.home.nixos =
    { config, lib, pkgs, ... }:
    let
      inherit (import ./_lua.nix { inherit lib; }) raw;
    in
    {
      home.packages = with pkgs; [
        #polkit
        lxqt.lxqt-policykit
        # The rice stack around the compositor: launcher, screenshots,
        # clipboard, brightness, and the daemons exec-once'd below.
        # hyprpaper/dunst/gammastep are installed here too — the
        # configs alone (xdg.configFile below) don't install binaries,
        # and without these the exec-once lines died with
        # command-not-found on first boot (no wallpaper, notifications,
        # or gamma: only waybar survived).
        wofi
        hyprpaper
        dunst
        gammastep
        # Locks the session around sleep (see hypridle.conf below):
        # under Hyprland logind's lid-switch suspend has no locking
        # companion unless hypridle runs one.
        hypridle
        grim
        slurp
        wl-clipboard
        cliphist
        brightnessctl
        networkmanagerapplet # tray applet under waybar (xmonad's nm-applet)
        pavucontrol
        libnotify # notify-send for the screenshot scripts
        jq # hypr-cycle-layout parses `hyprctl getoption -j`
        # Waybar/wofi/ghostty glyphs need the nerd font cut; without
        # fonts.fontconfig.enable the home-profile copy is invisible.
        nerd-fonts.jetbrains-mono
      ];

      fonts.fontconfig.enable = true;

      wayland.windowManager.hyprland = {
        enable = true;
        # The Lua config backend (hyprland.lua, the hl.* API): the
        # format Hyprland 0.55+ develops against — hyprlang is
        # deprecated and slated for removal, so this module speaks
        # Lua natively rather than pinning the legacy format.
        # Home-manager renders each settings key as an hl.<name>(...)
        # call: lists become one call per element, `{ _args = [...]; }`
        # becomes a multi-argument call (how hl.bind's key/dispatcher/
        # flags triple is expressed), and lib.generators.mkLuaInline
        # (the `raw` helper in the let above) splices raw Lua for the
        # hl.dsp.* dispatcher objects, which are runtime values no
        # serializer can emit. Dispatcher spellings below are verified
        # against the wiki's dispatcher/master-layout tables and
        # src/config/lua/bindings/LuaBindingsDispatchers.cpp (notably
        # window.move's `follow = false` == the old movetoworkspace
        # `silent`, i.e. xmonad's W.shift).
        configType = "lua";

        settings = {
          # Session daemons — launched on hyprland.start, not HM
          # services, so they never leak into the Plasma session (see
          # module header). HM injects its own systemd activation hook
          # (hyprland-session.target) separately from this.
          on = [
            {
              _args = [
                "hyprland.start"
                (raw ''
                  function()
                    hl.exec_cmd("waybar")
                    hl.exec_cmd("dunst")
                    hl.exec_cmd("hyprpaper")
                    hl.exec_cmd("gammastep")
                    hl.exec_cmd("hypridle")
                    hl.exec_cmd("nm-applet --indicator")
                    hl.exec_cmd("${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1")
                    hl.exec_cmd("wl-paste --type text --watch cliphist store")
                    hl.exec_cmd("wl-paste --type image --watch cliphist store")
                  end
                '')
              ];
            }
          ];

          env = [
            {
              _args = [
                "MOZ_ENABLE_WAYLAND"
                "1"
              ];
            }
            {
              _args = [
                "_JAVA_AWT_WM_NONREPARENTING"
                "1"
              ];
            }
            # Match the Plasma session's cursor/Qt theming so apps
            # feel at home; Breeze is installed system-wide via
            # plasma6.
            {
              _args = [
                "XCURSOR_THEME"
                "Breeze"
              ];
            }
            {
              _args = [
                "XCURSOR_SIZE"
                "24"
              ];
            }
            {
              _args = [
                "QT_QPA_PLATFORMTHEME"
                "kde"
              ];
            }
          ];
        };
      };

      # Hyprland's emergency fallback: when a session on the legacy
      # config manager reloads and finds no hyprland.conf (e.g. mid-
      # session switch to the Lua config), it WRITES a stub config
      # ("This config is a STUB!", SUPER+Q→kitty, SUPER+M→exit) as a
      # regular file — which then shadows hyprland.lua at next login
      # (happened on the lua migration: the running hyprlang session
      # reloaded after HM had already swapped the symlink). Sweep it
      # on every activation; only regular files, never HM symlinks.
      home.activation.hyprlandSweepLegacyConf = config.lib.dag.entryAfter [ "writeBoundary" ] ''
        if [ -f "$HOME/.config/hypr/hyprland.conf" ] && [ ! -L "$HOME/.config/hypr/hyprland.conf" ]; then
          rm -f -- "$HOME/.config/hypr/hyprland.conf"
        fi
      '';

      systemd.user.services.lxqt-policykit = {
        Unit = {
          Description = "LXQt PolicyKit Authentication Agent";
          Wants = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };

        Install = {
          WantedBy = [ "graphical-session.target" ];
        };

        Service = {
          Type = "simple";
          ExecStart = "${pkgs.lxqt.lxqt-policykit}/bin/lxqt-policykit-agent";
          Restart = "on-failure";
          RestartSec = 1;
        };
      };
    };
}
