{ ... }: {
  users.batman.home.nixos = { config, pkgs, ... }: {

    age.identityPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
    age.secrets.mutt-account.file = ../../secrets/mutt-account.age;

    home.packages = [ pkgs.mutt ];

    xdg.configFile."mutt/muttrc".text = ''
      source ${config.age.secrets.mutt-account.path}

      set editor = "nvim"
    '';
  };
}
