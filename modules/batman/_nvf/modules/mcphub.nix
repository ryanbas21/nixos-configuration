# MCPHub plugin, setup, and keybindings.
{ pkgs, ... }:
let vp = pkgs.vimPlugins;
in {
  vim.lazy.plugins = {
# ---- mcphub (mcp-hub binary is not in nixpkgs — gap; cmd-gated so it
      # only fails when actually opened)
      "${vp.mcphub-nvim.pname}" = {
        package = vp.mcphub-nvim;
        cmd = "MCPHub";
        after = ''
          require("mcphub").setup {
            auto_approve = false,
            config = vim.fn.expand "~/.config/mcphub/servers.json",
            use_bundled_binary = true,
            port = 37373,
            shutdown_delay = 60 * 10 * 1000,
            mcp_request_timeout = 60000,
          }
        '';
      };
  };
}
