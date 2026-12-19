# https://nginx.org/
# https://wiki.nixos.org/wiki/Nginx
{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  services.nginx = {
    nixos = { pkgs, ... }: {
      # gixy (run by services.nginx.validateConfigFile) doesn't know about
      # add_header_inherit, and flags every nested add_header as dropping
      # the global headers. Skip that check, since with merge it's wrong.
      nixpkgs.overlays = [
        (final: prev: {
          gixy = final.symlinkJoin {
            inherit (prev.gixy) name meta;
            paths = [ prev.gixy ];
            nativeBuildInputs = [ final.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/gixy --set GIXY_SKIPS add_header_redefinition
            '';
          };
        })
      ];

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

            # Use `add_header` in server/location blocks add to these
            # instead of replacing them (nginx >= 1.29.3)
            add_header_inherit merge;

            add_header X-Frame-Options "DENY" always;
            add_header X-Content-Type-Options "nosniff" always;
            add_header X-XSS-Protection "1; mode=block" always;
            add_header Referrer-Policy "same-origin" always;
          '';
      };
    };
  };
}
