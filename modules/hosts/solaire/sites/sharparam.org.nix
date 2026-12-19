# sharparam.org
# published from private org files repo
# repo: https://github.com/Sharparam/org
#
# The org repo builds the site with Nix in GitHub Actions and rsyncs it to
# `siteDir` as the `sharparam-org` user.
# That user's key may only run rrsync (write-only) into `siteDir`,
# so the private repo never has to be a flake input here.
#
# The roam/ dir has no index page, so fancyindex provides the listing.
{
  den.aspects.solaire = {
    nixos =
      { pkgs, ... }:
      let
        user = "sharparam-org";
        siteDir = "/var/lib/sharparam.org";
        deployKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJZloFl2xyBD1CYA7rLnMyf1styARZfHwjhsB8E3EDuQ sharparam.org deploy (github actions)";
      in
      {
        users.groups.${user} = { };
        users.users.${user} = {
          isSystemUser = true;
          group = user;
          home = siteDir;
          shell = pkgs.bashInteractive;
          openssh.authorizedKeys.keys = [
            ''restrict,command="${pkgs.rrsync}/bin/rrsync -wo ${siteDir}" ${deployKey}''
          ];
        };

        services.openssh.settings.AllowUsers = [ user ];

        systemd.tmpfiles.settings."10-sharparam-org".${siteDir}.d = {
          inherit user;
          group = user;
          mode = "0755";
        };

        services.nginx.additionalModules = [ pkgs.nginxModules.fancyindex ];

        services.nginx.virtualHosts."sharparam.org" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null; # Disable HTTP-01 webroot
          redirectCode = 308;

          root = siteDir;

          extraConfig = ''
            fancyindex on;
            fancyindex_exact_size off;
          '';
        };

        security.acme.certs."sharparam.org".extraDomainNames = [ "www.sharparam.org" ];
      };
  };
}
