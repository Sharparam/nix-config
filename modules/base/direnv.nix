{ inputs, ... }:
{
  flake-file.inputs.direnv-instant = {
    url = "github:Mic92/direnv-instant";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.base = {
    homeManager = {
      imports = [ inputs.direnv-instant.homeModules.direnv-instant ];

      programs = {
        direnv = {
          enable = true;
          nix-direnv = {
            enable = true;
          };
          config = {
            global = {
              load_dotenv = true;
              strict_env = true;
            };
          };
        };

        direnv-instant = {
          enable = true;
        };
      };
    };
  };
}
