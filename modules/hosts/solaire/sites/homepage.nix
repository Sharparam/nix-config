{
  den.aspects.solaire = {
    nixos =
      { pkgs, ... }:
      {
        services.nginx.virtualHosts."solaire.sharparam.net" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null; # Disable HTTP-01 webroot

          root = pkgs.local."solaire/homepage";
          locations."/" = {
            tryFiles = "$uri $uri/ =404";
          };
        };
      };
  };
}
