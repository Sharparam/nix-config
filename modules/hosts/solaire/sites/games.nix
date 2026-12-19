# Games site
# repo: https://github.com/Sharparam/games.sharparam.com
#
# Factorio maps from Mapshot are not part of the repo as they are too big.
# They are stored in a state dir and copied in manually with `rsync`.
{ lib, ... }:
let
  factorioMapsDir = "/var/lib/factorio-maps";
  factorioMaps = [
    "ShRools"
    "sa_vanilla"
  ];
in
{
  flake-file.inputs.games-site = {
    url = "github:Sharparam/games.sharparam.com";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.solaire = {
    nixos =
      { inputs', ... }:
      {
        systemd.tmpfiles.settings."10-factorio-maps".${factorioMapsDir}.d = {
          user = "sharparam";
          group = "users";
          mode = "0755";
        };

        services.nginx.virtualHosts."games.sharparam.com" = {
          forceSSL = true;
          useACMEHost = "sharparam.com";
          redirectCode = 308;

          root = inputs'.games-site.packages.default;

          locations = lib.mergeAttrsList (
            map (name: {
              "= /factorio/maps/${name}".return = "308 /factorio/maps/${name}/";
              "/factorio/maps/${name}/".alias = "${factorioMapsDir}/${name}/";
            }) factorioMaps
          );
        };
      };
  };
}
