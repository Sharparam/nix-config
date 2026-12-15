# Exposes flake apps under the name of each host / home for building with nh.
{ den, lib, ... }:
let
  keepCount = 3;
  keepAge = "7d";
  cleanArgs = "--keep ${toString keepCount} --keep-since ${keepAge}";
  cleanDates = "weekly";
  clean = {
    enable = lib.mkDefault true;
    extraArgs = lib.mkDefault cleanArgs;
    dates = lib.mkDefault cleanDates;
  };
in
{
  perSystem =
    { pkgs, ... }:
    {
      packages = den.lib.nh.denPackages { fromFlake = true; } pkgs;
    };

  den.default = {
    nixos = {
      programs.nh = {
        inherit clean;

        enable = lib.mkDefault true;
        flake = lib.mkDefault "/home/sharparam/repos/github.com/Sharparam/nix-config?submodules=1";
      };

      nix.gc.automatic = false;
    };

    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.nh ];

        # nix-darwin has no system-level nh clean, and the home-manager one
        # can't prune the root-owned system profile, so let nix.gc do it.
        # Stale generations keep old store paths alive; with
        # auto-optimise-store these can be hardlinks of current binaries,
        # which makes TCC resolve e.g. skhd to an ungranted path.
        nix.gc.options = lib.mkDefault "--delete-older-than ${keepAge}";

        environment.variables = {
          NH_FLAKE = lib.mkDefault "/Users/sharparam/repos/github.com/Sharparam/nix-config?submodules=1";
        };
      };

    homeManager =
      { config, pkgs, ... }:
      let
        flakePath = "${config.home.homeDirectory}/repos/github.com/Sharparam/nix-config?submodules=1";
        sessionVariables = {
          NH_FLAKE = flakePath;
        };
      in
      {
        programs.nh = {
          inherit clean;

          enable = lib.mkDefault true;
          flake = lib.mkDefault flakePath;
        };

        home.sessionVariables = sessionVariables;
        systemd.user.sessionVariables = sessionVariables;
        programs.zsh.sessionVariables = sessionVariables;
      };
  };
}
