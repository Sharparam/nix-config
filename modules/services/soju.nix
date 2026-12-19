{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  services.soju = {
    nixos = {
      services.soju = {
        enable = true;
        adminSocket.enable = mkDefault true;
        messageStoreDriver = mkDefault "db";
      };
    };
  };
}
