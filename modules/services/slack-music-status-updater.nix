{
  # Periodically sets the Slack status to the track currently playing on ListenBrainz
  # Uses the local slack-music-status package (`pkgs/by-name/slack-music-status`).
  #
  # Include on a host with `includes = [ <services/slack-music-status-updater> ];`.
  #
  # Uses sops secrets:
  #  - `slack-music-status/slack/token`
  #  - `slack-music-status/slack/cookie`
  services.slack-music-status-updater = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        inherit (lib) mkOption types;
        cfg = config.services.slack-music-status-updater;
        name = "slack-music-status-updater";
      in
      {
        options.services.slack-music-status-updater = {
          package = lib.mkPackageOption pkgs "slack-music-status" {
            default = [
              "local"
              "slack-music-status"
            ];
          };

          listenbrainzUser = mkOption {
            type = types.str;
            default = "Sharparam";
            description = "ListenBrainz user to read the currently playing track from.";
          };

          schedule = mkOption {
            type = with types; either str (listOf str);
            default = "Mon..Fri *-*-* 07..18:*:0/15 Europe/Stockholm";
            description = "When to update the status, in systemd.time(7) calendar event format.";
          };
        };

        config = {
          sops.secrets = {
            "slack-music-status/slack/token" = { };
            "slack-music-status/slack/cookie" = { };
          };

          systemd.services.${name} = {
            description = "Update Slack status with currently playing music from ListenBrainz";
            wants = [ "network-online.target" ];
            after = [ "network-online.target" ];

            environment = {
              LB_USERNAME = cfg.listenbrainzUser;
              # %d is the service's credentials directory
              SLACK_TOKEN_FILE = "%d/slack-token";
              SLACK_COOKIE_FILE = "%d/slack-cookie";
            };

            serviceConfig = {
              Type = "oneshot";
              ExecStart = lib.getExe cfg.package;

              LoadCredential = [
                "slack-token:${config.sops.secrets."slack-music-status/slack/token".path}"
                "slack-cookie:${config.sops.secrets."slack-music-status/slack/cookie".path}"
              ];

              DynamicUser = true;
              CapabilityBoundingSet = "";
              LockPersonality = true;
              MemoryDenyWriteExecute = true;
              PrivateDevices = true;
              ProtectClock = true;
              ProtectControlGroups = true;
              ProtectHome = true;
              ProtectHostname = true;
              ProtectKernelLogs = true;
              ProtectKernelModules = true;
              ProtectKernelTunables = true;
              ProtectProc = "invisible";
              RestrictAddressFamilies = [
                # AF_UNIX for name resolution through nscd/systemd-resolved
                "AF_UNIX"
                "AF_INET"
                "AF_INET6"
              ];
              RestrictNamespaces = true;
              RestrictRealtime = true;
              SystemCallArchitectures = "native";
              SystemCallFilter = [
                "@system-service"
                "~@privileged"
              ];
            };
          };

          systemd.timers.${name} = {
            description = "Periodically update Slack status with currently playing music";
            wantedBy = [ "timers.target" ];
            timerConfig = {
              OnCalendar = cfg.schedule;
              AccuracySec = "5s";
            };
          };
        };
      };
  };
}
