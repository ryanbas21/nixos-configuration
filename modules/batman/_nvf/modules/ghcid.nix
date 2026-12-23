# ghcid plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.extraPackages = [ pkgs.ghcid ];
  vim.lazy.plugins = {
# ---- ghcid (its nvim plugin lives at <pkg>/plugins/nvim in the repo)
      "${vp.ghcid.pname}" = {
        package = vp.ghcid;
        cmd = "Ghcid";
        ft = [ "haskell" ];
        after = ''
          vim.opt.rtp:append("${vp.ghcid}/plugins/nvim")
        '';
      };
  };
}
