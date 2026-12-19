{ lib, ... }:
let
  inherit (lib) mkDefault mkIf;
in
{
  programs.tailscale = {
    nixos =
      { config, ... }:
      let
        cfg = config.services.tailscale;
      in
      {
        services.tailscale = {
          enable = mkDefault true;
        };

        networking.firewall = {
          allowedUDPPorts = [ cfg.port ];
          trustedInterfaces = [ cfg.interfaceName ];
        };
      };
    darwin = {
      homebrew = {
        casks = [ "tailscale-app" ];
      };
    };
    homeManager =
      { pkgs, ... }:
      let
        isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
      in
      mkIf (!isDarwin) {
        services.tailscale-systray.enable = mkDefault true;
      };
  };
}
