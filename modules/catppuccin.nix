# https://nix.catppuccin.com/
{
  __findFile,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) mkDefault;

  # latte, frappe, macchiato, mocha
  flavor = "frappe";
  accent = "mauve";
in
{
  flake-file.inputs.catppuccin = {
    url = "github:catppuccin/nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Core theme: the catppuccin modules plus flavor and accent. Part of base,
  # since base modules (zsh, delta, vim, ...) read `config.catppuccin.flavor`.
  den.aspects.base.includes = [ <catppuccin/theme> ];

  den.aspects.catppuccin.provides.theme = {
    nixos = {
      imports = [ inputs.catppuccin.nixosModules.catppuccin ];

      catppuccin = {
        enable = mkDefault true;
        autoEnable = mkDefault true;
        accent = mkDefault accent;
        flavor = mkDefault flavor;
        cache.enable = mkDefault true;
      };
    };

    homeManager = {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];

      catppuccin = {
        enable = mkDefault true;
        autoEnable = mkDefault true;
        accent = mkDefault accent;
        flavor = mkDefault flavor;

        cache.enable = mkDefault true;

        nvim.enable = mkDefault false;

        # We manage this manually to ensure correct load order
        zsh-syntax-highlighting.enable = mkDefault false;
      };
    };
  };

  # Desktop parts: cursors, GTK and the greeter, on top of the theme. Includes
  # the theme itself for users that don't get base (e.g. root).
  den.aspects.catppuccin = {
    includes = [ <catppuccin/theme> ];

    nixos =
      { config, pkgs, ... }:
      let
        inherit (config) catppuccin;
        inherit (catppuccin) cursors;
        cursors-pkg = pkgs.catppuccin-cursors."${catppuccin.flavor}${lib.toSentenceCase cursors.accent}";
        cursors-name = "catppuccin-${cursors.flavor}-${cursors.accent}-cursors";
      in
      {
        environment.systemPackages = [
          cursors-pkg
        ];

        catppuccin.cursors = {
          enable = mkDefault true;
          accent = mkDefault "dark";
        };

        services.displayManager.noctalia-greeter = {
          cursorTheme = {
            package = cursors-pkg;
            name = cursors-name;
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      let
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
      in
      {
        catppuccin.cursors = {
          enable = mkDefault (!isDarwin);
          accent = mkDefault "dark";
        };

        gtk.enable = mkDefault (!isDarwin);

        home = {
          pointerCursor = lib.mkIf (!isDarwin) {
            enable = mkDefault true;
            dotIcons.enable = mkDefault true;
            gtk = {
              enable = mkDefault true;
            };
            x11 = {
              enable = mkDefault true;
            };
          };
        };
      };
  };
}
