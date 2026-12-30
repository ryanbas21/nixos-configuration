{ pkgs, ... }:
let
  mdkite = pkgs.vimUtils.buildVimPlugin {
    pname = "mdkite.nvim";
    version = "unstable";
    src = pkgs.fetchFromGitHub {
      owner = "selimacerbas";
      repo = "mdkite.nvim";
      rev = "main";
      hash = "sha256-lJTAJkCspkuV/uTuXk6hrmgO03u9QI3OmmMpNoZlQNo=";
    };
  };

  kitehost = pkgs.vimUtils.buildVimPlugin {
    pname = "kitehost.nvim";
    version = "unstable";
    src = pkgs.fetchFromGitHub {
      owner = "selimacerbas";
      repo = "kitehost.nvim";
      rev = "main";
      hash = "sha256-XHbCbooxN+29qCQT9XasihZFdYonDaWufFUSNowNdnk=";
    };
  };

in
{
  vim.lazy.plugins = {
    "kitehost.nvim" = {
      package = kitehost;
      lazy = false;
    };

    "mdkite.nvim" = {
      package = mdkite;
      lazy = false;
      after = ''
        require("mdkite").setup({
          browser = {
            "env",
            "XDG_CONFIG_HOME=/home/batman/.config",
            "firefox",
          },
          open_browser = true,
          mermaid_renderer = "rust",
        })
      '';
    };
  };

  vim.keymaps = [
    {
      mode = "n";
      key = "<leader>mp";
      action = ":MdKite toggle<CR>";
      desc = "Toggle Markdown Preview";
    }
  ];
}
