{ __findFile, lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.server = {
    includes = [
      <services/fail2ban>
    ];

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
