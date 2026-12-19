{ __findFile, ... }:
{
  den.hosts.x86_64-linux.solaire = {
    users = {
      deploy = { };
      sharparam = { };
    };
  };

  den.aspects.solaire = {
    includes = [
      <base>
      <server>

      <services/nginx>
      <services/slack-music-status-updater>
    ];

    nixos = { config, ... }: {
      networking = {
        hostName = "solaire";
        domain = "sharparam.net";
      };

      users = {
        motd = builtins.readFile ./motd.txt;
        mutableUsers = false;
        users = {
          sharparam = {
            hashedPasswordFile = config.sops.secrets."users/sharparam/hashed-password".path;
          };
        };
      };

      sops.secrets = {
        "slack-music-status/slack/token".sopsFile = ./secrets.yaml;
        "slack-music-status/slack/cookie".sopsFile = ./secrets.yaml;
      };

      # This value determines the NixOS release from which the default
      # settings for stateful data, like file locations and database versions
      # on your system were taken. It‘s perfectly fine and recommended to leave
      # this value at the release version of the first install of this system.
      # Before changing this value read the documentation for this option
      # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
      system.stateVersion = "26.11"; # Did you read the comment?
    };

    provides.to-users = {
      homeManager = {
        home.stateVersion = "26.11";
      };
    };
  };
}
