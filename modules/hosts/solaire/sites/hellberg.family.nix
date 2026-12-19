{
  den.aspects.solaire = {
    nixos =
      { pkgs, ... }:
      {
        services.nginx.virtualHosts."hellberg.family" = {
          forceSSL = true;
          enableACME = true;
          acmeRoot = null; # Disable HTTP-01 webroot

          root = pkgs.local."solaire/hellberg-family";
        };

        security.acme.certs."hellberg.family".extraDomainNames = [ "www.hellberg.family" ];
      };
  };
}
