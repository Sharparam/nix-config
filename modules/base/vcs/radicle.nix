{ lib, ... }:
let
  inherit (lib) mkDefault mkIf mkMerge;
in
{
  den.aspects.base = {
    includes = [
      ({ home }: {
        # The security issue is about private repos,
        # which I don't use radicle for, so allowing 1.10.3 is fine.
        homeManager.nixpkgs.config.permittedInsecurePackages = [
          "radicle-node-1.10.3"
        ];
      })
    ];
    os = {
      nixpkgs.config.permittedInsecurePackages = [
        "radicle-node-1.10.3"
      ];
    };
    homeManager =
      {
        config,
        pkgs,
        ...
      }:
      let
        inherit (config) sops;
      in
      mkMerge [
        {
          programs.radicle.enable = mkDefault false;
          services.radicle.node.enable = mkDefault false;
        }

        # Enable flags outside this block: HM services.radicle.node.enable
        # sets programs.radicle.enable, so gating node.enable on it would loop.
        (mkIf config.programs.radicle.enable {
          home.packages = [
            # pkgs.radicle-tui
            # pkgs.radicle-desktop
          ];

          sops = {
            secrets."radicle/public-key".path = "${config.home.homeDirectory}/.radicle/keys/radicle.pub";
            secrets."radicle/private-key".path = "${config.home.homeDirectory}/.radicle/keys/radicle";
            templates."radicle-node.env".content = ''
              RAD_PASSPHRASE="${sops.placeholder."radicle/passphrase"}"
            '';
          };
          programs.radicle = {
            uri = {
              rad = {
                browser = {
                  preferredNode = mkDefault "seed.rad.sharparam.com";
                };
              };
            };
            settings = {
              node = {
                seedingPolicy = {
                  default = mkDefault "block";
                };
                connect = [
                  "z6MkoGNAbLuAjQoJBSiwvmoGAM9CDp8idGjiABJEBUQyucqs@seed.rad.sharparam.com:8776"
                ];
              };
              preferredSeeds = [
                "z6MkoGNAbLuAjQoJBSiwvmoGAM9CDp8idGjiABJEBUQyucqs@seed.rad.sharparam.com:8776"
              ];
              publicExplorer = "https://rad.sharparam.com/nodes/$host/$rid$path";
            };
          };
          services.radicle = {
            node = {
              lazy = {
                enable = mkDefault true;
                exitIdleTime = mkDefault "30min";
              };
              args = "--secret '${sops.secrets."radicle/private-key".path}'";
            };
          };
          systemd.user.services."radicle-node" = {
            Service = {
              EnvironmentFile = sops.templates."radicle-node.env".path;
              BindReadOnlyPaths = [
                "${config.xdg.configHome}/sops-nix/secrets/radicle"
              ];
            };
          };
        })
      ];
  };
}
