{
  __findFile,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkDefault;
  username = "sharparam";
  fullName = "Adam Hellberg";
  email = "sharparam@sharparam.com";
  keys = config.keys.sharparam;
  _1passwordPublicKey = keys.ssh."1password";
  gitSigningKey = "key::${_1passwordPublicKey}";
  jjSigningKey = _1passwordPublicKey;
  authorizedKeys = [
    _1passwordPublicKey
    keys.ssh.yubikey-5nfc-main
    keys.ssh.yubikey-5nfc-backup
    keys.ssh.yubikey-5cnfc-main
  ];
  profile = {
    inherit fullName;
    email = mkDefault email;
    git.signingKey = gitSigningKey;
    jujutsu.signingKey = jjSigningKey;
    ssh = {
      inherit authorizedKeys;
      publicKey = _1passwordPublicKey;
    };
  };
  profileSchema = { config, lib, ... }: { config = lib.mkIf (config.userName == username) profile; };
in
{
  # Hack to set defaults for sharparam user on all hosts/homes
  den.schema.user = profileSchema;
  den.schema.home = profileSchema;

  den.aspects.sharparam = {
    includes = [
      <nix-allowed-user>
      <nix-trusted-user>
      <den/define-user>
      <den/primary-user>
      (<den/user-shell> "zsh")

      <sharparam/gpg>
      <sharparam/secrets>

      <base>

      <programs/ansible>
      <programs/btop>
      <programs/glow>
      <programs/helix>
    ];

    provides.to-hosts = {
      nixos = {
        services.openssh.settings.AllowUsers = [ "sharparam" ];
      };

      darwin = {
        # TODO: Configure better? Without hardcoding username
        system.defaults.screencapture.location = "/Users/sharparam/Pictures/screenshots/";
      };
    };

    homeManager =
      { lib, pkgs, ... }:
      let
        nproc = lib.meta.getExe' pkgs.coreutils "nproc";
        sessionVariables = {
          ANSIBLE_NOCOWS = 1;
          BROWSER = "firefox";
          CMAKE_GENERATOR = "Ninja";
          DOTNET_CLI_TELEMETRY_OPTOUT = 1;
          MAKEFLAGS = "-j$(${nproc})";
        };
        wallpapers = pkgs.local."sharparam/wallpapers";
      in
      {
        home = {
          inherit sessionVariables;

          file =
            let
              profilePicture = ../../../assets/sharparam/profile.png;
            in
            {
              ".face".source = profilePicture;
              "pictures/profile.png".source = profilePicture;
              "pictures/screenshots/.keep".text = "";
              "pictures/wallpapers/nix.png".source = "${wallpapers}/share/wallpapers/nix-black-4k.png";
              "repos/.keep".text = "";
            };
        };

        systemd.user = { inherit sessionVariables; };
      };
  };
}
