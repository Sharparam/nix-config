# Generates the MOTD with rust-motd.
# https://github.com/rust-motd/rust-motd
#
# The NixOS module only generates rust-motd's legacy TOML config, so this adds
# options for the KDL config and points the upstream service at that instead.
#
# Components are a list and are displayed in list order. When defining them in
# multiple modules, use `lib.mkBefore`/`lib.mkAfter`/`lib.mkOrder` to place them.
#
# Values use the format of home-manager's `toKDL`:
#
#   { command = "hostname"; }                  # command "hostname"
#   { uptime._props.prefix = "Up"; }           # uptime prefix="Up"
#   { last-run = { }; }                        # last-run
#   {                                          # fail2ban {
#     fail2ban._children = [                   #   jail "sshd"
#       { jail = "sshd"; }                     # }
#     ];
#   }
{ inputs, ... }:
let
  toKDL = inputs.home-manager.lib.hm.generators.toKDL { escapeBackslashes = true; };
in
{
  programs.rust-motd = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        inherit (lib)
          mkDefault
          mkForce
          mkIf
          mkOption
          types
          ;
        cfg = config.programs.rust-motd;

        hasComponent = name: lib.any (lib.hasAttr name) cfg.components;

        mkConfig =
          global:
          toKDL {
            _children = [
              { inherit global; }
              { components._children = cfg.components; }
            ];
          };

        # rust-motd exits successfully on config errors, which would end up as
        # the MOTD, so check the config at build time. There's no check command,
        # but the version is validated after everything else has been parsed and
        # before any component runs, so with a bad version the only error left
        # in a valid config is the one about the version.
        configFile =
          pkgs.runCommand "rust-motd.kdl"
            {
              __structuredAttrs = true;
              nativeBuildInputs = [ pkgs.rust-motd ];
              text = mkConfig cfg.global;
              checkText = mkConfig (cfg.global // { version = "check"; });
            }
            ''
              printf '%s\n' "$checkText" > check.kdl
              result=$(rust-motd check.kdl 2>&1)
              if [[ $result != *"only supported config version"* ]]; then
                printf '%s\n' "$result" >&2
                exit 1
              fi
              printf '%s\n' "$text" > "$out"
            '';
      in
      {
        options.programs.rust-motd = {
          global = mkOption {
            type = with types; attrsOf anything;
            default = { };
            example = {
              progress-width = 60;
            };
            description = "Contents of the `global` node in the KDL config.";
          };

          components = mkOption {
            type = with types; listOf (attrsOf anything);
            default = [ ];
            example = [
              { command = "hostname"; }
              { uptime._props.prefix = "Up"; }
            ];
            description = "Components to show, in order, with one component per list element.";
          };
        };

        config = {
          assertions = [
            {
              # The upstream module always sets `settings.global`.
              assertion = lib.attrNames cfg.settings == [ "global" ];
              message = "`programs.rust-motd.settings` is unused, set `programs.rust-motd.components` instead.";
            }
            {
              assertion = lib.all (component: lib.length (lib.attrNames component) == 1) cfg.components;
              message = "Each element in `programs.rust-motd.components` must contain exactly one component.";
            }
          ];

          programs.rust-motd = {
            enable = true;
            enableMotdInSSHD = mkDefault true;
            global.version = mkDefault "1.0";
          };

          systemd.services.rust-motd = {
            path = lib.optional (hasComponent "fail2ban") config.services.fail2ban.package;

            serviceConfig.ExecStart = mkForce (
              pkgs.writeShellScript "update-motd" ''
                ${lib.getExe pkgs.rust-motd} ${configFile} > motd
              ''
            );
          };

          # Already shown by the last-login component.
          services.openssh.settings.PrintLastLog = mkIf (hasComponent "last-login") (mkDefault false);
        };
      };
  };
}
