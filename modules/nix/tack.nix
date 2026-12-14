{ inputs, config, ... }:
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

  perSystem =
    { pkgs, ... }:
    {
      checks.tack-pins =
        pkgs.runCommand "check-tack-pins"
          {
            writeTack = config.flake-file.apps.write-tack pkgs;
            committed = ../../.tack/pins.toml;
            nativeBuildInputs = [ pkgs.diffutils ];
            preferLocalBuild = true;
          }
          ''
            generated=$(grep -o '/nix/store/[^ ]*-pins\.toml' "$writeTack/bin/write-tack" | head -n1)
            if [ -z "$generated" ]; then
              echo "could not find the generated pins.toml in write-tack" >&2
              exit 1
            fi
            if ! diff -u "$committed" "$generated"; then
              echo ".tack/pins.toml is out of date; run \`just update\`" >&2
              exit 1
            fi
            touch $out
          '';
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
