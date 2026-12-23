# Explicit imports for shared editor features and plugin integrations.
{ ... }:
{
  imports = [
    ../editor/default.nix
    ../ui/default.nix
    ../git.nix
    ./canola.nix
    ./diagnostics.nix
    ./formatting.nix
    ./hover.nix
    ./inc-rename.nix
    ./leetcode.nix
    ./lsp-actions.nix
    ./markview.nix
    ./mcphub.nix
    ./neotest.nix
    ./overseer.nix
    ./package-info.nix
    ./trouble.nix
    ./ts-error-translator.nix
    ./which-key.nix
  ];
}
