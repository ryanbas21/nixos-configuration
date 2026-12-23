# TypeScript diagnostic translation plugin.
{ pkgs, ... }:
let ts-error-translator-nvim = pkgs.vimUtils.buildVimPlugin {
  pname = "ts-error-translator-nvim"; version = "558abff"; doCheck = false;
  src = pkgs.fetchFromGitHub { owner = "dmmulroy"; repo = "ts-error-translator.nvim"; rev = "558abff11b9e8f4cefc0de09df780c56841c7a4b"; hash = "sha256-kjZwfvb0B7GC4dBBSdgC/zRmCUCfCm4H5J+8SFzANJ4="; };
};
in {
  vim.lazy.plugins = {
# ---- ts-error-translator (ft-triggered, no config in the spec)
      "${ts-error-translator-nvim.pname}" = {
        package = ts-error-translator-nvim;
        ft = [ "ts" "typescript" "typescriptreact" ];
      };
  };
}
