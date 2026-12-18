{ __findFile, lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.networking.provides.networkd = {
    includes = [ <networking/resolved> ];

    nixos = {
      networking = {
        useNetworkd = mkDefault true;
        useDHCP = mkDefault false;
      };

      systemd.network.enable = true;
    };
  };
}
