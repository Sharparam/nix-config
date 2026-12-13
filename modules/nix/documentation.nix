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
      nixos.enable = mkDefault false;
    };
  };
}
