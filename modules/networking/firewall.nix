{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.networking.provides.firewall = {
    nixos = {
      # Open ports temporarily with
      # `firewall-cmd --add-port=PORT/PROTO` (runtime only, gone on reload)
      networking.firewall.enable = mkDefault true;
      services.firewalld.enable = mkDefault true;

      # Required by firewalld's default nftables backend
      networking.nftables.enable = mkDefault true;

      systemd.services.tailscaled.serviceConfig.Environment = [
        "TS_DEBUG_FIREWALL_MODE=nftables"
      ];
    };
  };
}
