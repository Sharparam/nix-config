{ lib, ... }:
{
  flake-file.inputs.darwin = {
    url = lib.mkDefault "github:nix-darwin/nix-darwin";
    inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    patches = [
      # openssh: Add mldsa44-ed25519 key type
      # TODO: Remove when merged
      "https://github.com/nix-darwin/nix-darwin/pull/1965"
    ];
  };
}
