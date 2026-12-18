{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.networking.provides.resolved = {
    nixos = {
      services.resolved.enable = mkDefault true;
    };
  };
}
