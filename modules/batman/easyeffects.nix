{ ... }: {
  users.batman.home.nixos = { pkgs, ... }: {
    services.easyeffects = {
      enable = true;
      preset = "cabs-fav"; # filename without .json
    };

    # Output (speakers/headphones) preset. Use "easyeffects/input/..." if it's a mic preset.
    xdg.dataFile."easyeffects/output/cabs-fav.json".source = pkgs.fetchurl {
      name = "cabs-fav.json";
      url = "https://gist.githubusercontent.com/cab404/aeb2482e1af6fc463e1154017c566560/raw/3d40d870e4b496b0dc029fff50544d7d31ba5992/Cab's%20Fav.json";
      hash = "sha256-qp30nc4SY7DMz+HXkYTIpY5aVBAyqJQfRbFZR8OWo8g=";
    };
  };
}
