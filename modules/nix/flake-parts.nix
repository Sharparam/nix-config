{ inputs, lib, ... }:
{
  imports = [
    (inputs.flake-parts.flakeModules.modules or { })
  ];

  flake-file.inputs.flake-parts = {
    url = lib.mkDefault "github:hercules-ci/flake-parts";
    inputs.nixpkgs-lib.follows = lib.mkDefault "nixpkgs";
  };
}
