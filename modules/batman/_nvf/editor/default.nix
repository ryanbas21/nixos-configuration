# Explicit imports for core editing workflows.
{ ... }:
{
  imports = [
    ./autopairs.nix
    ./completion.nix
    ./files.nix
    ./folds.nix
    ./snippets.nix
    ./terminal.nix
    ./treesitter-endwise.nix
  ];
}
