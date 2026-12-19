# Apps site
# repo: https://github.com/Sharparam/apps.sharparam.com
{
  flake-file.inputs.apps-site = {
    url = "github:Sharparam/apps.sharparam.com";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.solaire = {
    nixos =
      { inputs', ... }:
      {
        services.nginx.virtualHosts."apps.sharparam.com" = {
          forceSSL = true;
          useACMEHost = "sharparam.com";
          redirectCode = 308;

          root = inputs'.apps-site.packages.default;
        };
      };
  };
}
