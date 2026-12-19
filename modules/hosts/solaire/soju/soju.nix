# soju IRC bouncer
# https://soju.im/
#
# Listens on localhost, with nginx as reverse proxy
#  - ircs on 6697 (nginx stream terminates TLS and passes PROXY protocol)
#  - ident on 113 (nginx stream)
#  - https://soju.sharparam.com: /socket (WebSocket, used by gamja) and /uploads
#
# Uses sops secrets:
#  - `soju/oauth2/client-id`: Authentik client ID for soju application
#  - `soju/oauth2/client-secret`: Authentik client secret for soju application
#
# State is in /var/lib/soju (/var/lib/private/soju, since soju uses `DynamicUser`).
{ __findFile, ... }:
{
  den.aspects.solaire = {
    includes = [ <services/soju> ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.services.soju;

        ports = {
          irc = 1348;
          http = 1349;
          ident = 1350;
        };

        oauth2 = {
          host = "auth.sharparam.com";
          path = "/application/o/soju";
        };

        motd = pkgs.writeText "soju-motd.txt" ''
          Welcome to Sharparam's Soju instance!
        '';

        acmeDir = config.security.acme.certs."sharparam.com".directory;
      in
      {
        sops.secrets."soju/oauth2/client-id".sopsFile = ../secrets.yaml;
        sops.secrets."soju/oauth2/client-secret".sopsFile = ../secrets.yaml;

        services.soju = {
          hostName = "soju.sharparam.com";
          httpOrigins = [ "gamja.sharparam.com" ];
          listen = [
            "irc+insecure://127.0.0.1:${toString ports.irc}"
            "http+insecure://127.0.0.1:${toString ports.http}"
            "ident://127.0.0.1:${toString ports.ident}"
          ];
          # nginx: PROXY protocol for IRC, X-Forwarded-For for HTTP
          acceptProxyIP = [ "localhost" ];
          extraConfig = ''
            title "Sharparam's Soju instance"
            db sqlite3 /var/lib/soju/soju.db
            file-upload fs /var/lib/soju/uploads
            motd ${motd}
          '';
        };

        # soju's config has no include directive, and the auth line has secrets
        # in it, so the full config is generated on start in the runtime directory.
        # `sojuctl` still uses the generated config without secrets,
        # which is fine since it only needs the admin socket.
        systemd.services.soju.serviceConfig = {
          LoadCredential = [
            "oauth2-id:${config.sops.secrets."soju/oauth2/client-id".path}"
            "oauth2-secret:${config.sops.secrets."soju/oauth2/client-secret".path}"
          ];
          ExecStart = lib.mkForce (
            pkgs.writeShellScript "soju-start" ''
              set -eu
              umask 077
              conf="$RUNTIME_DIRECTORY/soju.conf"
              {
                cat ${cfg.configFile}
                printf 'auth oauth2 https://%s:%s@%s%s\n' \
                  "$(cat "$CREDENTIALS_DIRECTORY/oauth2-id")" \
                  "$(cat "$CREDENTIALS_DIRECTORY/oauth2-secret")" \
                  ${oauth2.host} ${oauth2.path}
              } > "$conf"
              exec ${lib.getExe' cfg.package "soju"} -config "$conf"
            ''
          );
        };

        networking.firewall.allowedTCPPorts = [
          6697 # ircs
          113 # ident
        ];

        services.nginx = {
          streamConfig = ''
            server {
              listen 6697 ssl;
              listen [::]:6697 ssl;

              ssl_certificate ${acmeDir}/fullchain.pem;
              ssl_certificate_key ${acmeDir}/key.pem;
              ssl_trusted_certificate ${acmeDir}/chain.pem;
              ssl_protocols TLSv1.2 TLSv1.3;

              proxy_protocol on;
              proxy_pass 127.0.0.1:${toString ports.irc};
            }

            server {
              listen 113;
              listen [::]:113;

              proxy_pass 127.0.0.1:${toString ports.ident};
            }
          '';

          virtualHosts."soju.sharparam.com" = {
            forceSSL = true;
            useACMEHost = "sharparam.com";
            root = pkgs.writeTextDir "index.html" (builtins.readFile ./index.html);
            locations = {
              "/socket" = {
                proxyPass = "http://127.0.0.1:${toString ports.http}";
                proxyWebsockets = true;
                extraConfig = ''
                  proxy_read_timeout 600s;
                '';
              };
              "/uploads" = {
                proxyPass = "http://127.0.0.1:${toString ports.http}";
                extraConfig = ''
                  proxy_read_timeout 600s;
                  client_max_body_size 50m;
                '';
              };
            };
          };
        };
      };
  };
}
