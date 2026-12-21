{ ... }: {
  users.batman.nixos.base = { ... }: {
    services.tailscale = {
      enable = true;
      extraSetFlags = [ "--accept-routes" ];

    };
  };
}

