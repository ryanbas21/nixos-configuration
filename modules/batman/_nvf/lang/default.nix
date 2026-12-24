# Explicit imports for language-owned configuration.
{ ... }:
{
  imports = [
    ./application.nix
    ./config-files.nix
    ./dprint.nix
    ./frontend.nix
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
    ./systems.nix
    ./typescript.nix
    ./web.nix
    ./yaml.nix
  ];
}
