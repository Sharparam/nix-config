let
  packages =
    pkgs:
    builtins.attrValues {
      inherit (pkgs)
        alejandra
        cachix
        deadnix
        dix
        nil
        nix-diff
        nix-health
        nix-output-monitor
        nix-prefetch-git
        nixd
        nixfmt
        nixpkgs-review
        nurl
        nvd
        rom
        statix
        ;
    };
in
{
  flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

  den.default = {
    includes = [
      (
        { home }:
        {
          homeManager =
            { pkgs, ... }:
            {
              nix.settings.use-xdg-base-directories = true;
              home.packages = packages pkgs;
            };
        }
      )
    ];
    os =
      {
        lib,
        pkgs,
        ...
      }:
      let
        inherit (lib) mkDefault;
      in
      {
        environment.systemPackages = packages pkgs;

        nix = {
          settings = {
            allowed-users = [ "@wheel" ];
            trusted-users = [ "@wheel" ];
            auto-optimise-store = true;
            experimental-features = [
              "nix-command"
              "flakes"
              # Lix names it singular while CppNix names it plural, for some asinine reason
              # Support only Lix's version for now
              # Places that hardcode use of CppNix will just have to avoid using
              # the pipe operator (like in `devenv.nix` files).
              "pipe-operator" # Lix
            ];
            http-connections = 50;
            log-lines = 50;
            warn-dirty = false;
            sandbox = mkDefault "relaxed";
          };
          gc = {
            automatic = lib.mkDefault true;
          };
        };
      };

    nixos = {
      nix = {
        settings = {
          use-xdg-base-directories = true;
        };
      };
    };

    darwin = {
      nix = {
        settings = {
          # TODO: Broken on nix-darwin
          # See: https://github.com/LnL7/nix-darwin/issues/943
          # See: https://github.com/LnL7/nix-darwin/issues/947
          use-xdg-base-directories = false;

          # 2026-11-19: Sandbox broken on macOS 27.x
          # See: https://git.lix.systems/lix-project/lix/issues/1308
          sandbox = false;
        };
      };
    };
  };
}
