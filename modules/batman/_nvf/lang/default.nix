# Explicit imports for language-owned configuration.
{ ... }:
{
  imports = [
    ./elm.nix
    ./gleam.nix
    ./haskell.nix
    ./lua.nix
    ./markdown.nix
    ./nix.nix
    ./ocaml.nix
    ./purescript.nix
    ./python.nix
    ./rescript.nix
    ./simple.nix
    ./typescript.nix
    ./yaml.nix
  ];
}
