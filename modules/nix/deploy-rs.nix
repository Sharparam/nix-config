# https://github.com/serokell/deploy-rs
#
# Adds a `deploy` class for host aspects for deploy-rs node settings:
#
#   den.aspects.<name>.deploy = {
#     enable = true;
#     # hostname = "...";  # defaults to networking.fqdn
#   };
#
# Every host with `deploy.enable` becomes a node in `flake.deploy`.
# Deploy with `deploy .#solaire` (or `deploy` for every node) from the devshell.
#
# Nodes log in as `deploy` user (users/deploy.nix) by default, which
# has passwordless sudo and is a trusted Nix user, so store paths can be copied
# without signing and activation needs no password.
#
# Important notes:
# The class is routed into a `deploy` option in the host's NixOS config (the
# same way den's `wsl` class is routed into `wsl`), rather than straight into
# `flake.deploy.nodes.<host>`: den's `flake` class only merges one level deep,
# so hosts writing `flake.deploy.nodes.<host>` would silently overwrite each
# other. Living in the NixOS config also lets settings default from it, e.g.
# the hostname from `networking.fqdn`. `osConfig` is the host's NixOS config,
# as in the `user` class.
# See the warning in Den's docs:
#   https://den.denful.dev/guides/flake-outputs/#a-top-level-attribute-per-host-deploy-images
{
  config,
  den,
  inputs,
  lib,
  ...
}:
let
  inherit (lib)
    filterAttrs
    mapAttrs
    mkEnableOption
    mkOption
    optionalAttrs
    recursiveUpdate
    types
    ;

  # Overlay to use deploy-rs from nixpkgs, so it doesn't build from the flake
  # (as recommended in deploy-rs README)
  deployPkgs =
    system:
    let
      pkgs = import inputs.nixpkgs { inherit system; };
    in
    import inputs.nixpkgs {
      inherit system;
      overlays = [
        inputs.deploy-rs.overlays.default
        (_final: prev: {
          deploy-rs = {
            inherit (pkgs) deploy-rs;
            inherit (prev.deploy-rs) lib;
          };
        })
      ];
    };

  # The NixOS side of the `deploy` class. Freeform, so any deploy-rs node
  # setting (sshOpts, remoteBuild, magicRollback, profiles.system.*, ...) can
  # be set; the options below are only the ones with defaults of our own.
  deployOptions =
    { config, pkgs, ... }:
    {
      options.deploy = mkOption {
        description = "deploy-rs node settings for this host, set through the `deploy` class.";
        default = { };
        type = types.submodule {
          freeformType = (pkgs.formats.json { }).type;
          options = {
            enable = mkEnableOption "deploying this host with deploy-rs";
            hostname = mkOption {
              type = types.str;
              default = config.networking.fqdnOrHostName;
              defaultText = lib.literalExpression "config.networking.fqdnOrHostName";
              description = "Address deploy-rs connects to.";
            };
            sshUser = mkOption {
              type = types.str;
              default = "deploy";
              description = "User deploy-rs logs in as over SSH.";
            };
            user = mkOption {
              type = types.str;
              default = "root";
              description = "User the profile is activated as (via sudo).";
            };
          };
        };
      };
    };

  nodes = mapAttrs (
    name: nixos:
    let
      inherit (nixos.pkgs.stdenv.hostPlatform) system;
      settings = removeAttrs nixos.config.deploy [ "enable" ];
    in
    recursiveUpdate settings {
      profiles.system.path = (deployPkgs system).deploy-rs.lib.activate.nixos nixos;
    }
  ) (filterAttrs (_: nixos: nixos.config.deploy.enable or false) config.flake.nixosConfigurations);
in
{
  flake-file.inputs.deploy-rs = {
    url = "github:serokell/deploy-rs";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.classes.deploy.description = "deploy-rs node settings, routed to the host's NixOS config at `deploy`";

  den.policies.deploy-to-host =
    { host, ... }:
    lib.optionals (host.class == "nixos") [
      (den.lib.policy.provide {
        class = "nixos";
        module = deployOptions;
      })
      (den.lib.policy.route {
        fromClass = "deploy";
        intoClass = "nixos";
        path = [ "deploy" ];
        adaptArgs = args: args // { osConfig = args.config; };
      })
    ];

  den.schema.host.includes = [ den.policies.deploy-to-host ];

  flake.deploy = {
    # on by default, but this makes it explicit
    magicRollback = true;
    autoRollback = true;

    inherit nodes;
  };

  # Schema check plus a build of each node's activation script, under the
  # node's own system (so darwin doesn't try to build Linux nodes).
  perSystem =
    { system, ... }:
    let
      own = filterAttrs (_: node: node.profiles.system.path.system or null == system) nodes;
    in
    {
      checks = optionalAttrs (own != { }) (
        (deployPkgs system).deploy-rs.lib.deployChecks (config.flake.deploy // { nodes = own; })
      );
    };
}
