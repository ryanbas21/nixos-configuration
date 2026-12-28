# hyprlock and hypridle: lock screen and lid/suspend behavior.
{ inputs, ... }:

{
  users.batman.home.nixos =
    { ... }:
    let
      inherit (import ./_theme.nix) everforest;
      wallpaper = "${inputs.summer-day-and-night}/wallpapers/summer-night.png";
    in
    {
      programs.hyprlock = {
        enable = true;
        settings = {
          auth = {
            fingerprint.enabled = true;
          };
          general = {
            disable_loading_bar = true;
            grace = 5;
          };
          background = {
            monitor = "";
            path = wallpaper;
            blur_passes = 2;
            blur_size = 6;
          };
          input-field = {
            monitor = "";
            size = "300 50";
            outline_thickness = 2;
            dots_size = 0.2;
            fade_timeout = 2000;
            position = "0, -150";
            halign = "center";
            valign = "center";
            "col.outer_frame" = "rgb(${everforest.accent})";
          };
          label = [
            {
              monitor = "";
              text = "$TIME";
              font_size = 90;
              position = "0, 100";
              halign = "center";
              valign = "center";
              color = "rgb(${everforest.fg})";
            }
            {
              monitor = "";
              text = "hi, batman";
              font_size = 20;
              position = "0, 30";
              halign = "center";
              valign = "center";
              color = "rgb(${everforest.grey1})";
            }
          ];
        };
      };

      # Lid-close behavior under Hyprland, in three moving parts:
      #
      # 1. The lid switch itself is logind's job here — no powerdevil
      #    runs in this session, so nothing inhibits HandleLidSwitch
      #    and logind's lidSwitch=suspend (framework/_power.nix)
      #    fires: close the lid, the machine sleeps (s2idle, pinned
      #    in _power.nix), the panel goes dark with it.
      # 2. hypridle subscribes to logind's PrepareForSleep signal and
      #    runs before_sleep_cmd *before the system sleeps* — whoever
      #    asked for the suspend (lid close, the exit menu's
      #    `systemctl suspend`, an ssh `systemctl suspend` from the
      #    desktop). Result: wake up to hyprlock (fprint works — see
      #    the PAM stack in computers/framework/_pam.nix).
      # 3. Idle-timeout listeners are left out on purpose; add e.g.
      #    `listener { timeout = 600  on-timeout = ... }` blocks for
      #    idle lock/dpms if wanted — the general block below is the
      #    lid/suspend half only.
      #
      # Under Plasma this same role belongs to powerdevil
      # (LidAction=Sleep is its default) plus kscreenlocker's
      # LockOnResume=true default, which is why this file keeps it
      # session-scoped to Hyprland.
      xdg.configFile."hypr/hypridle.conf".text = ''
        general {
            lock_cmd = pidof hyprlock || hyprlock
            unlock_cmd = pkill -xu "$USER" -USR1 hyprlock
            before_sleep_cmd = pidof hyprlock || hyprlock
            after_sleep_cmd = hyprctl dispatch dpms on
        }
      '';
    };
}
