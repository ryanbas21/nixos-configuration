# Monitor, gaps, borders, animations and window rules.
{ ... }:

{
  users.batman.home.nixos =
    { ... }:
    let
      inherit (import ./_theme.nix) everforest rgba;
    in
    {
      wayland.windowManager.hyprland.settings = {
        monitor = [
          {
            output = "";
            mode = "preferred";
            position = "auto";
          }
        ];

        # Config sections, one hl.config({...}) call. Fields match
        # the generated Lua stubs in the hyprland package
        # (share/hypr/stubs/hl.meta.lua).
        config = [
          {
            general = {
              # xmonad: 20px screen gaps + 6px window spacing.
              gaps_in = 6;
              gaps_out = 20;
              border_size = 4;
              # everforest: cream active border, mossy inactive.
              col = {
                active_border = rgba everforest.fg;
                inactive_border = rgba everforest.bg5;
              };
              # The xmonad-like master+stack comes first; SUPER+E
              # flips to dwindle at runtime.
              layout = "master";
              resize_on_border = true;
            };
            decoration = {
              rounding = 10;
              blur.enabled = false;
              # The rice's signature flat "3D" bottom edge: a shadow
              # pinned below the window (range 0, offset y+10).
              shadow = {
                enabled = true;
                range = 0;
                render_power = 4;
                color = rgba everforest.accent;
                color_inactive = "rgba(2b312fff)";
                scale = 1.0;
                # Vec2Like parses positional pairs only — {x=,y=}
                # keyed tables trip "vec2 type requires exactly
                # 2 elements" despite the stub alias allowing both.
                offset = [
                  0
                  10
                ];
              };
            };
            master = {
              # xmonad Tall: master 2/3 of the screen; new windows
              # join the stack ("slave"), not the master pane.
              mfact = 0.67;
              new_status = "slave";
            };
            dwindle.preserve_split = true;
            group.col = {
              border_active = rgba everforest.bg5;
              border_inactive = rgba everforest.fg;
            };
            input = {
              kb_layout = "us";
              numlock_by_default = true;
              follow_mouse = 1;
              touchpad.natural_scroll = true;
            };
            misc = {
              # xmonad's focus follows activation — jump to windows
              # that ask for attention.
              focus_on_activate = true;
              # Belt-and-braces behind hyprpaper: never fall back to
              # the built-in mascot wallpapers / logo if hyprpaper
              # is slow or dead.
              force_default_wallpaper = 0;
              disable_hyprland_logo = true;
            };
            ecosystem = {
              # 0.56 renders a Windows-style "Go to settings to
              # activate Hyprland" donation nag over the wallpaper
              # until switched off — the documented off switch.
              no_donation_nag = true;
            };
          }
        ];

        # Animation curves: hl.curve(name, {type="bezier", points}),
        # then hl.animation({leaf=..., speed=..., bezier=...,
        # style=...}) per animation.
        curve = [
          {
            _args = [
              "slow"
              {
                type = "bezier";
                points = [
                  [
                    0
                    0.85
                  ]
                  [
                    0.3
                    1
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "overshot"
              {
                type = "bezier";
                points = [
                  [
                    0.7
                    0.6
                  ]
                  [
                    0.1
                    1.1
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "bounce"
              {
                type = "bezier";
                points = [
                  [
                    1
                    1.6
                  ]
                  [
                    0.1
                    0.85
                  ]
                ];
              }
            ];
          }
        ];
        animation = [
          {
            leaf = "windows";
            enabled = true;
            speed = 5;
            bezier = "bounce";
            style = "popin";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 20;
            bezier = "default";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 5;
            bezier = "overshot";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 6;
            bezier = "overshot";
            style = "slidevert";
          }
          {
            leaf = "windowsIn";
            enabled = true;
            speed = 5;
            bezier = "slow";
            style = "popin";
          }
        ];

        # Window rules: the xmonad ManageHook (firefox → ws2, Gimp
        # float) plus the rice's utility floats and vicinae's
        # launcher popup.
        window_rule = [
          {
            name = "firefox-to-ws2";
            match.class = "^firefox$";
            workspace = "2";
          }
          {
            name = "gimp-float";
            match.class = "^gimp$";
            float = true;
          }
          {
            name = "pavucontrol-float";
            match.class = "^pavucontrol$";
            float = true;
            center = true;
            size = [
              600
              800
            ];
          }
          {
            name = "calculator-float";
            match.class = "^org\\.gnome\\.Calculator$";
            float = true;
            size = [
              490
              600
            ];
          }
          {
            name = "blueman-float";
            match.class = "^blueman-manager$";
            float = true;
          }
          {
            name = "dialog-replace";
            match.title = "^Confirm to replace files$";
            float = true;
          }
          {
            name = "dialog-progress";
            match.title = "^File Operation Progress$";
            float = true;
          }
          {
            name = "steam-news";
            match.title = "^Steam - News$";
            float = true;
          }
          {
            name = "vicinae-float";
            match.class = "^vicinae$";
            float = true;
            center = true;
          }
        ];

        # The rice's no-anim slurp overlay — now expressible again:
        # the Lua layerrule form is documented, unlike 0.56's
        # hyprlang field/value pairs.
        layer_rule = [
          {
            name = "no-anim-selection";
            match.namespace = "^selection$";
            no_anim = true;
          }
        ];

        # Three-finger horizontal swipe switches workspaces.
        gesture = [
          {
            fingers = 3;
            direction = "horizontal";
            action = "workspace";
          }
        ];
      };
    };
}
