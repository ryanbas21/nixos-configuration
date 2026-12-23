# Explicit language-server module imports and activation registry.
{ lib, ... }:
{
  options.ryan.nvim.lspServers = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Language servers enabled by the NVF Neovim configuration.";
  };

  imports = [
    ./angularls.nix
    ./bashls.nix
    ./clojure_lsp.nix
    ./cssls.nix
    ./dprint.nix
    ./elixirls.nix
    ./elmls.nix
    ./eslint.nix
    ./gleam.nix
    ./gopls.nix
    ./hls.nix
    ./html.nix
    ./jdtls.nix
    ./jsonls.nix
    ./lua_ls.nix
    ./marksman.nix
    ./nixd.nix
    ./ocamllsp.nix
    ./prismals.nix
    ./purescriptls.nix
    ./pyright.nix
    ./rescript.nix
    ./rust_analyzer.nix
    ./stylelint_lsp.nix
    ./svelte.nix
    ./tailwindcss.nix
    ./ts_ls.nix
    ./tsgo.nix
    ./yamlls.nix
  ];
}
