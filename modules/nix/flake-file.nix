{
  config,
  lib,
  ...
}:
{
  # Not flake-file's `dendritic` module: it pulls in `flakeModules.default`,
  # whose `write-flake` and `check-flake-file` expect inputs to be declared in
  # `flake.nix`.
  imports = [
    # inputs.flake-file.flakeModules.flake-options
    # These "auto follow" modules never seem to work properly
    # inputs.flake-file.flakeModules.allfollow
    # inputs.flake-file.flakeModules.nix-auto-follow
  ];

  flake-file.inputs.flake-file.url = lib.mkDefault "github:denful/flake-file";

  perSystem =
    { pkgs, ... }:
    {
      packages = lib.mapAttrs (_: app: app pkgs) config.flake-file.apps;
    };
}
