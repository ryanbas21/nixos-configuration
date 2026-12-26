# Git setup
{ ... }: {
  users.batman.home.base = { ... }: {
    programs.git = {
      enable = true;
      settings = {
        pull.rebase = true;
        rebase.autoStash = true;
        rerere.enabled = true;
        user.name = "ryan bas";
        user.email = "18267769+ryanbas21@users.noreply.github.com";
        init.defaultBranch = "main";
        push = {
          autoSetupRemote = true;
        };
        merge = {
          conflictStyle = "zdiff3";
        };
        alias = {
          co = "checkout";
          cob = "checkout -b";
          st = "status";
          sync = "!git pull --rebase && git push";
          po = "push origin";
        };
      };
    };
  };

  # The signing subkey is provisioned by gpg.nix on NixOS only.
  # Keep signing opt-in to that profile so standalone macOS Home
  # Manager configurations don't fail commits due to a missing key.
  users.batman.home.nixos = { ... }: {
    programs.git.signing = {
      # Dedicated signing SUBKEY fingerprint (rsa4096, [S],
      # 2026-09-09); update this when rotating the subkey.
      key = "0818A0D4E91914B4265FD243D1ADFE3B04FA3CE2";
      signByDefault = true;
    };
  };
}
