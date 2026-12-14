{ __findFile, lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.aspects.deploy = {
    includes = [
      <nix-allowed-user>
      <nix-trusted-user>
      <den/define-user>
      (<den/user-shell> "zsh")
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
  };
}
