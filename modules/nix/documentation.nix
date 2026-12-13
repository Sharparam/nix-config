{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.default = {
    os.documentation = {
      enable = mkDefault false;
      doc.enable = mkDefault false;
      info.enable = mkDefault false;
      man.enable = mkDefault false;
    };

    nixos.documentation = {
      dev.enable = mkDefault false;
      nixos.enable = mkDefault false;
    };
  };
}
