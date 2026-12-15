# https://secretspec.dev/
{ lib, ... }:
let
  inherit (lib) mkDefault hiPrio;
in
{
  den.aspects.base = {
    homeManager =
      { pkgs, ... }:
      {
        programs.secretspec = {
          enable = mkDefault true;
          # devenv bundles its own (older) bin/secretspec, which collides in
          # home-manager-path; prefer the standalone package.
          package = mkDefault (hiPrio pkgs.secretspec);
        };
      };
  };
}
