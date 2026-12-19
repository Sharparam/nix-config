# https://nginx.org/
# https://wiki.nixos.org/wiki/Nginx
{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  services.nginx = {
    nixos = { pkgs, ... }: {
      networking.firewall.allowedTCPPorts = [
        80
        443
      ];
      services.nginx = {
        enable = mkDefault true;
        # Mainline is recommended rather than default stable
        package = pkgs.nginxMainline;

        recommendedBrotliSettings = mkDefault true;
        recommendedTlsSettings = mkDefault true;
        recommendedGzipSettings = mkDefault true;
        recommendedOptimisation = mkDefault true;
        recommendedProxySettings = mkDefault true;
        recommendedUwsgiSettings = mkDefault true;

        commonHttpConfig =
          let
            realIpsFromList = lib.strings.concatMapStringsSep "\n" (x: "set_real_ip_from  ${x};");
            fileToList = x: lib.strings.splitString "\n" (builtins.readFile x);
            cfipv4 = fileToList (
              # nurl https://www.cloudflare.com/ips-v4 -f fetchurl
              pkgs.fetchurl {
                url = "https://www.cloudflare.com/ips-v4";
                hash = "sha256-8Cxtg7wBqwroV3Fg4DbXAMdFU1m84FTfiE5dfZ5Onns=";
              }
            );
            cfipv6 = fileToList (
              # nurl https://www.cloudflare.com/ips-v6 -f fetchurl
              pkgs.fetchurl {
                url = "https://www.cloudflare.com/ips-v6";
                hash = "sha256-np054+g7rQDE3sr9U8Y/piAp89ldto3pN9K+KCNMoKk=";
              }
            );
          in
          ''
            ${realIpsFromList cfipv4}
            ${realIpsFromList cfipv6}
            real_ip_header CF-Connecting-IP;
          '';
      };
    };
  };
}
