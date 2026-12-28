
{ mkModuleOption, unfreeNames, cachixCache, ... }: {
  options.nixos.modules.base = mkModuleOption { key = "base"; };

  config.nixos.modules.base = { lib, pkgs, ... }: {
    boot.loader.systemd-boot.enable = lib.mkDefault true;
    boot.loader.efi.canTouchEfiVariables = true;



    networking.networkmanager.enable = true;

    time.timeZone = "America/Denver";

    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    environment.profiles = [
      "$HOME/.nix-profile"
      "/etc/profiles/per-user/$USER"
    ];

    users.defaultUserShell = pkgs.fish;

    nixpkgs.config.allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) unfreeNames;

    programs.fish.enable = true;


    programs.gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };


    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "prohibit-password"; # nixpkgs default, pinned to be self-documenting
      };
    };

    programs.ssh.knownHosts = {
      "github.com".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
      "192.168.1.82".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINtxzFwIX6e97M/y8aeL0qdI1lM7IykhxS49fe99c0b0";
    };

    networking.firewall.enable = true;
    networking.nftables.enable = true;
    nix.settings = {
      substituters = [
        "http://192.168.1.82:5000"
        cachixCache.url
        "https://psysonic.cachix.org"
        "https://vicinae.cachix.org"
        "https://cache.numtide.com"
        "https://cache.nixos.org/"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "psysonic.cachix.org-1:M9cQyQ7tgvUWOQ5Pyt8ozlMoPLtOZir6MfRuTH9/VYA="
        "nix-cache-1:SpVt1hjpAaEgQqnY1cIm5tjTETZbG5dQmGZ3rDbTyJc="
        "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
        cachixCache.publicKey

      ];

      experimental-features = [ "nix-command" "flakes" ];

      keep-derivations = true;
      keep-outputs = true;
      min-free = 20 * 1024 * 1024 * 1024;
      max-free = 40 * 1024 * 1024 * 1024;

      post-build-hook = "${pkgs.writeShellScript "push-to-harmonia" ''
    set -f # no globbing while word-splitting OUT_PATHS
    export NIX_SSHOPTS="-o ConnectTimeout=5 -o StrictHostKeyChecking=yes -o BatchMode=yes -o IdentitiesOnly=yes -o IdentityFile=/home/batman/.ssh/harmonia"
    nix copy --to ssh://remotebuild@192.168.1.82 $OUT_PATHS || true
  ''}";

    };
  };
}
