{ __findFile, lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.server = {
    includes = [
      # We could include <networking/networkd> here, but it's possible we might
      # want to use different setups depending on the server, so leave it up
      # to each host to choose networking implementation.
      <networking/firewall>

      <services/fail2ban>

      <programs/borg>
    ];

    nixos = {
      boot.tmp.cleanOnBoot = mkDefault true;

      security.pam = {
        sshAgentAuth.enable = mkDefault true;
      };

      services = {
        openssh.settings.AllowUsers = [ "deploy" ];

        tailscale = {
          # openFirewall = mkDefault true;
          useRoutingFeatures = mkDefault "server";
        };
      };
    };
  };
}
