# package-info plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- package-info (setupOpts taken from the spec's `opt` table — the
      # spec's `opts` key was a typo, so the table was never applied before)
      "${vp.package-info-nvim.pname}" = {
        package = vp.package-info-nvim;
        ft = "json";
        setupModule = "package-info";
        setupOpts = {
          colors = {
            up_to_date = "#3C4048";
            outdated = "#d19a66";
            invalid = "#ee4b2b";
          };
          icons = {
            enable = true;
            style = {
              up_to_date = "|  ";
              outdated = "|  ";
              invalid = "|  ";
            };
          };
          autostart = true;
          hide_up_to_date = true;
          hide_unstable_versions = false;
          package_manager = "pnpm";
        };
        keys = [
          {
            key = "<leader>pi";
            mode = "n";
            action = "<cmd>lua require('package-info').install()<CR>";
            desc = "Packages install";
          }
          {
            key = "<leader>pp";
            mode = "n";
            action = "<cmd>lua require('package-info').change_version()<CR>";
            desc = "Packages change version";
          }
          {
            key = "<leader>pt";
            mode = "n";
            action = "<cmd>lua require('package-info').toggle()<CR>";
            desc = "Packages toggle";
          }
          {
            key = "<leader>pu";
            mode = "n";
            action = "<cmd>lua require('package-info').update()<CR>";
            desc = "Packages update";
          }
          {
            key = "<leader>pd";
            mode = "n";
            action = "<cmd>lua require('package-info').delete()<CR>";
            desc = "Packages delete";
          }
        ];
      };
  };
}
