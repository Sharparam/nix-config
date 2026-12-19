# opentracker BitTorrent tracker
# https://erdgeist.org/arts/software/opentracker/
#
#  - UDP: udp://tracker.sharparam.com:6969/announce (opentracker directly)
#  - HTTP: https://tracker.sharparam.com/announce (nginx proxy to opentracker)
#  - https://tracker.sharparam.com: static site (`pkgs/by-name/solaire/tracker`)
#    stats at /mrtg/
#
# opentracker keeps everything in memory, so it has no state.
# The MRTG graphs and their history are in /var/lib/tracker-stats,
# regenerated every 5 minutes by tracker-stats.timer.
{
  den.aspects.solaire.nixos =
    { lib, pkgs, ... }:
    let
      domain = "tracker.sharparam.com";
      port = 6969;
      statsDir = "/var/lib/tracker-stats";

      # nixpkgs builds with only WANT_FULLSCRAPE (and IPv4+IPv6)
      opentracker = pkgs.opentracker.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace Makefile \
            --replace-fail '#FEATURES+=-DWANT_ACCESSLIST_BLACK' 'FEATURES+=-DWANT_ACCESSLIST_BLACK' \
            --replace-fail '#FEATURES+=-DWANT_IP_FROM_PROXY' 'FEATURES+=-DWANT_IP_FROM_PROXY'
        '';
      });

      # Without libpng and zlib, configure's gdImagePng check fails to link,
      # so mrtg falls back to GIF graphs
      mrtg = pkgs.mrtg.overrideAttrs (old: {
        buildInputs = old.buildInputs ++ [
          pkgs.libpng
          pkgs.zlib
        ];
      });

      blacklist = pkgs.writeText "opentracker-blacklist" ''
        24d7168d715ea3e0920eeebf34384d71bb358147
      '';

      configFile = pkgs.writeText "opentracker.conf" ''
        listen.tcp 127.0.0.1:${toString port}
        listen.udp 0.0.0.0:${toString port}
        listen.udp [::]:${toString port}
        access.blacklist ${blacklist}
        # Trust X-Forwarded-For from nginx
        access.proxy 127.0.0.1
      '';

      statsUrl = mode: "http://127.0.0.1:${toString port}/stats?mode=${mode}";

      mrtgConfig = pkgs.writeText "tracker-mrtg.cfg" ''
        EnableIPv6: no
        WorkDir: ${statsDir}
        Options[_]:
        YSize[_]: 150
        PageFoot[_]: <p><a href="/mrtg/">Go back</a></p>

        PageTop[tracker-conn]: <h1>Connections/min</h1><hr>
        Target[tracker-conn]: `curl --silent ${statsUrl "conn"}`
        MaxBytes[tracker-conn]: 100000000
        Title[tracker-conn]: Connections/min
        Options[tracker-conn]: growright, nopercent, perminute
        YLegend[tracker-conn]: Requests/min
        ShortLegend[tracker-conn]: requests/min
        LegendI[tracker-conn]: Requests
        LegendO[tracker-conn]: Announces
        Legend1[tracker-conn]: Requests
        Legend2[tracker-conn]: Announces

        PageTop[tracker-peer]: <h1>Downloaders and Seeders</h1><hr>
        Target[tracker-peer]: `curl --silent ${statsUrl "peer"}`
        MaxBytes[tracker-peer]: 100000000
        Title[tracker-peer]: Downloaders and Seeders
        Options[tracker-peer]: growright, nopercent, gauge
        YLegend[tracker-peer]: Peers
        ShortLegend[tracker-peer]: peers
        LegendI[tracker-peer]: Downloaders
        LegendO[tracker-peer]: Seeders
        Legend1[tracker-peer]: Number of Downloaders and Seeders for complete Tracker
        Legend2[tracker-peer]: Number of Seeders for complete Tracker

        PageTop[tracker-udp4]: <h1>UDP Connections</h1><hr>
        Target[tracker-udp4]: `curl --silent ${statsUrl "udp4"}`
        MaxBytes[tracker-udp4]: 100000000
        Title[tracker-udp4]: UDP connections
        Options[tracker-udp4]: growright, nopercent, perminute
        YLegend[tracker-udp4]: UDP requests/min
        ShortLegend[tracker-udp4]: udp requests/min
        LegendI[tracker-udp4]: Requests
        LegendO[tracker-udp4]: Announces
        Legend1[tracker-udp4]: Requests
        Legend2[tracker-udp4]: Announces

        PageTop[tracker-tcp4]: <h1>TCP Connections</h1><hr>
        Target[tracker-tcp4]: `curl --silent ${statsUrl "tcp4"}`
        MaxBytes[tracker-tcp4]: 100000000
        Title[tracker-tcp4]: TCP connections
        Options[tracker-tcp4]: growright, nopercent, perminute
        YLegend[tracker-tcp4]: TCP requests/min
        ShortLegend[tracker-tcp4]: tcp requests/min
        LegendI[tracker-tcp4]: Requests
        LegendO[tracker-tcp4]: Announces
        Legend1[tracker-tcp4]: Requests
        Legend2[tracker-tcp4]: Announces

        PageTop[tracker-scrp]: <h1>Scrape Connections</h1><hr>
        Target[tracker-scrp]: `curl --silent ${statsUrl "scrp"}`
        MaxBytes[tracker-scrp]: 100000000
        Title[tracker-scrp]: Scrape connections
        Options[tracker-scrp]: growright, nopercent, perminute
        YLegend[tracker-scrp]: Scrape requests/min
        ShortLegend[tracker-scrp]: scrape requests/min
        LegendI[tracker-scrp]: TCP Scrapes
        LegendO[tracker-scrp]: UDP Scrapes
        Legend1[tracker-scrp]: TCP Scrapes
        Legend2[tracker-scrp]: UDP Scrapes

        PageTop[tracker-torr]: <h1>Number of Torrents</h1><hr>
        Target[tracker-torr]: `curl --silent ${statsUrl "torr"}`
        MaxBytes[tracker-torr]: 100000000
        Title[tracker-torr]: Number of Torrents
        Options[tracker-torr]: growright, nopercent, gauge
        YLegend[tracker-torr]: Torrents
        ShortLegend[tracker-torr]: torrents
        LegendI[tracker-torr]: Torrents
        LegendO[tracker-torr]:
        Legend1[tracker-torr]: Torrents
        Legend2[tracker-torr]:
      '';
    in
    {
      services.opentracker = {
        enable = true;
        package = opentracker;
        extraOptions = "-f ${configFile}";
      };

      # Run unprivileged instead of starting as root to chroot and drop privileges
      systemd.services.opentracker.serviceConfig = {
        DynamicUser = true;
        WorkingDirectory = lib.mkForce "/";
        Restart = "on-failure";
        RestartSec = 5;

        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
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

      networking.firewall.allowedUDPPorts = [ port ];

      # Static user so nginx can read the state directory
      # (DynamicUser state is under the 0700 /var/lib/private)
      users.users.tracker-stats = {
        isSystemUser = true;
        group = "tracker-stats";
      };
      users.groups.tracker-stats = { };

      systemd.services.tracker-stats = {
        description = "Generate MRTG stats for opentracker";
        after = [ "opentracker.service" ];
        wants = [ "opentracker.service" ];
        path = [
          pkgs.curl
          mrtg
        ];
        script = ''
          mrtg \
            --lock-file "$RUNTIME_DIRECTORY/mrtg.lock" \
            --confcache-file "$STATE_DIRECTORY/mrtg.ok" \
            ${mrtgConfig}
          indexmaker \
            --title="Sharparam tracker stats" \
            --subtitle="Dates & times are in UTC" \
            --pageend='<p><a href="/">Go back</a></p>' \
            --output="$STATE_DIRECTORY/index.html" \
            ${mrtgConfig}
        '';
        serviceConfig = {
          Type = "oneshot";
          User = "tracker-stats";
          Group = "tracker-stats";
          StateDirectory = "tracker-stats";
          StateDirectoryMode = "0755";
          RuntimeDirectory = "tracker-stats";
          UMask = "0022";

          CapabilityBoundingSet = "";
          LockPersonality = true;
          NoNewPrivileges = true;
          PrivateDevices = true;
          PrivateTmp = true;
          ProtectClock = true;
          ProtectControlGroups = true;
          ProtectHome = true;
          ProtectHostname = true;
          ProtectKernelLogs = true;
          ProtectKernelModules = true;
          ProtectKernelTunables = true;
          ProtectProc = "invisible";
          ProtectSystem = "strict";
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_INET6"
          ];
          RestrictNamespaces = true;
          RestrictRealtime = true;
          SystemCallArchitectures = "native";
        };
      };

      systemd.timers.tracker-stats = {
        description = "Regularly generate MRTG stats for opentracker";
        wantedBy = [ "timers.target" ];
        timerConfig.OnCalendar = "*:0/5";
      };

      services.nginx.virtualHosts.${domain} = {
        forceSSL = true;
        useACMEHost = "sharparam.com";
        root = pkgs.local."solaire/tracker";

        extraConfig = ''
          add_header Strict-Transport-Security "max-age=63072000; preload" always;
        '';

        locations = {
          "~ ^/(announce|scrape|stats)" = {
            proxyPass = "http://127.0.0.1:${toString port}";
            # X-Forwarded-For must be only the client's address: opentracker
            # uses the first address in it, which a client could otherwise set
            recommendedProxySettings = false;
            extraConfig = ''
              proxy_set_header Host $host;
              proxy_set_header X-Forwarded-For $remote_addr;
              proxy_set_header X-Forwarded-Proto $scheme;
            '';
          };

          "= /mrtg".return = "301 /mrtg/";
          "/mrtg/".alias = "${statsDir}/";
        };
      };
    };
}
