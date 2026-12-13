{ inputs, ... }:
let
  substituters = [
    "https://cache.manic.systems"
  ];

  trusted-public-keys = [
    "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
  ];

  nix.settings = {
    inherit substituters trusted-public-keys;
  };
in
{
  imports = [ inputs.flake-file.flakeModules.tack ];

  flake-file.inputs.tack = {
    url = "github:manic-systems/tack";
  };

  flake-file.tack = {
    # We use unstable, where tack seems to be up to date enough
    # if this stops being the case, re-enable the lines below that pull tack
    # from the flake on GitHub instead.
    package = pkgs: pkgs.tack;
    # package =
    #   pkgs: inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.default or pkgs.tack;

    recomposable = true;

    allFollow = {
      crane = "crane";
      flake-parts = "flake-parts";
      nix-darwin = "darwin";
      nixpkgs-lib = "nixpkgs-lib";
      systems = "systems";
    };
  };

  den.default =
    let
      sessionVariables = {
        TACK_NIX_CONF_TOKENS = "1";
      };
    in
    {
      os = { inherit nix; };

      nixos = {
        programs.tack = {
          enable = true;
          nixConfTokens = true;
        };
      };

      darwin = { pkgs, ... }: {
        environment.systemPackages = [ pkgs.tack ];
        environment.variables = sessionVariables;
      };

      homeManager = { pkgs, ... }: {
        inherit nix;
        home.packages = [ pkgs.tack ];
        home.sessionVariables = sessionVariables;
        systemd.user.sessionVariables = sessionVariables;
        programs.zsh.sessionVariables = sessionVariables;
      };
    };
}
