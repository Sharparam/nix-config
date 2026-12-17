{ lib, ... }:
let
  latest = pkgs: pkgs.lixPackageSets.lix_2_96;

  withCppNixPipeOperators =
    pkgs: pkg: exe:
    pkgs.symlinkJoin {
      inherit (pkg) pname version meta;
      paths = [ pkg ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/${exe}" \
          --suffix NIX_CONFIG $'\n' 'extra-experimental-features = pipe-operators'
      '';
    };

  overlay = final: prev: {
    inherit (latest prev)
      # https://git.lix.systems/lix-project/lix/issues/980
      # nixpkgs-review
      # nix-direnv
      nix-du
      nix-eval-jobs
      nix-fast-build
      nix-init
      nix-update
      nixos-anywhere
      # nil
      # nurl
      colmena
      ;

    # No Lix build of nixd exists: https://github.com/nix-community/nixd/issues/704
    nixd = withCppNixPipeOperators prev prev.nixd "nixd";

    comma = prev.comma.override {
      nix = (latest final).lix;
    };

    # cachix and devenv require CppNix for some reason
    # cachix = prev.cachix;
    devenv = withCppNixPipeOperators prev (prev.devenv.override { nixd = prev.nixd; }) "devenv";

    # Still can't disable CppNix entirely :(
    # nixVersions = throw "CppNix bad, use Lix instead";
    lixPackageSets = prev.lixPackageSets.extend (
      finalSet: prevSet: {
        lix_2_95 = throw "Upgrade to Lix 2.96 or newer";
        latest = throw "`latest` is outdated, use `lix_2_96` explicitly";
      }
    );
  };

  subs = {
    substituters = [
      "https://cache.lix.systems"
    ];

    trusted-public-keys = [
      "cache.lix.systems:aBnZUw8zA7H35Cz2RyKFVs3H4PlGTLawyY5KRbvJR8o="
    ];
  };

  hmAspect =
    { home }:
    {
      homeManager.nixpkgs.overlays = [ overlay ];
    };
in
{
  den.default = {
    includes = [ hmAspect ];
    os =
      { pkgs, ... }:
      {
        nixpkgs.overlays = [ overlay ];

        nix = {
          package = (latest pkgs).lix;
          settings = subs;
        };
      };

    homeManager =
      { pkgs, ... }:
      let
        inherit (latest pkgs) lix nix-direnv;
      in
      {
        nix = {
          package = lib.mkDefault lix;
          settings = subs;
        };

        programs = {
          direnv.nix-direnv.package = nix-direnv;
        };

        services = {
          lorri.nixPackage = lix;
        };
      };
  };
}
