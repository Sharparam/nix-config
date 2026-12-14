{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.server = {
    nixos = {
      security.pam = {
        sshAgentAuth.enable = mkDefault true;
      };

      services = {
        openssh.settings.AllowUsers = [ "deploy" ];
      };
    };
  };
}
