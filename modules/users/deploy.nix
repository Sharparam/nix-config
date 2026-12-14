{
  __findFile,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkDefault;
  username = "deploy";
  authorizedKeys = builtins.attrValues {
    inherit (config.keys.sharparam.ssh)
      "1password"
      yubikey-5nfc-main
      yubikey-5nfc-backup
      yubikey-5cnfc-main
      ;
  };
in
{
  # Hack to set defaults for deploy user on all hosts
  den.schema.user =
    { config, lib, ... }:
    lib.mkIf (config.userName == username) {
      fullName = username;
      ssh = { inherit authorizedKeys; };
    };

  den.aspects.deploy = {
    includes = [
      <nix-allowed-user>
      <nix-trusted-user>
      <den/define-user>
      (<den/user-shell> "zsh")

      # Keys come from the user's `ssh.authorizedKeys` (see users/schema.nix).
      <ssh/authorized-keys>
    ];

    user = {
      uid = mkDefault 2000;
      name = "deploy";
      description = "System deploy user";
      extraGroups = [
        "sudo"
        "wheel"
      ];
    };

    provides.to-hosts = {
      nixos = {
        # deploy only exists to deploy, and can only log in with an SSH key:
        # let it sudo without a password so deploys don't need agent forwarding.
        security.sudo.extraRules = [
          {
            users = [ username ];
            commands = [
              {
                command = "ALL";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];
      };
    };
  };
}
