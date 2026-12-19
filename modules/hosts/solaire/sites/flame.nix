{
  den.aspects.solaire = {
    nixos =
      { pkgs, ... }:
      {
        services.nginx.virtualHosts."flame.sharparam.com" = {
          forceSSL = true;
          useACMEHost = "sharparam.com";
          root = pkgs.local."solaire/flame";
        };
      };
  };
}
