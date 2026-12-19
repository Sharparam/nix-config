# Main site (https://github.com/Sharparam/sharparam.github.io)
# Also proxies Matrix client/federation paths to shanalotte
{ lib, ... }:
let
  inherit (lib) concatStringsSep mapAttrsToList;

  mkHeaders =
    headers:
    concatStringsSep "\n" (
      mapAttrsToList (name: value: ''add_header ${name} "${value}" always;'') headers
    );

  permissionsPolicy = "geolocation=(none), midi=(none), notifications=(none), push=(none), sync-xhr=(self), microphone=(none), camera=(none), magnetometer=(none), gyroscope=(none), speaker=(none), vibrate=(none), fullscreen=(self), payment=(none)";

  siteHeaders = {
    Permissions-Policy = permissionsPolicy;
    Strict-Transport-Security = "max-age=63072000; preload";
    Content-Security-Policy = "default-src https:; style-src https: 'unsafe-inline'; script-src 'self'; connect-src https: wss:; object-src 'none'; base-uri 'none'; form-action https:; frame-ancestors 'none'; upgrade-insecure-requests";
  };

  matrixWellKnownHeaders = {
    Access-Control-Allow-Origin = "*";
  };

  # Explicit headers instead of recommendedProxySettings, since Host must be
  # the upstream's name, not $host
  mkMatrixProxy = upstream: {
    proxyPass = "https://${upstream}";
    recommendedProxySettings = false;
    extraConfig = ''
      proxy_set_header Host ${upstream};
      proxy_set_header X-Real-IP $remote_addr;
      proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
      proxy_set_header X-Forwarded-Proto $scheme;
      proxy_ssl_server_name on;
    '';
  };
in
{
  flake-file.inputs.sharparam-site = {
    url = "github:Sharparam/sharparam.github.io";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.solaire = {
    nixos =
      { inputs', ... }:
      {
        services.nginx.virtualHosts = {
          "sharparam.com" = {
            forceSSL = true;
            useACMEHost = "sharparam.com";
            redirectCode = 308;

            root = inputs'.sharparam-site.packages.default;

            extraConfig = ''
              ${mkHeaders siteHeaders}

              index index.html index.htm;
              error_page 404 /404.html;
              client_max_body_size 20M;
              keepalive_timeout 10;
            '';

            locations = {
              "~ ^/_matrix/client/(.*)/(login|logout|refresh)" = mkMatrixProxy "auth.matrix.sharparam.com" // {
                priority = 100;
              };

              "~* ^(/_matrix|/_synapse/client)" = mkMatrixProxy "matrix.sharparam.com" // {
                priority = 200;
              };

              # Files come from the site package
              "^~ /.well-known/matrix" = {
                extraConfig = ''
                  ${mkHeaders matrixWellKnownHeaders}
                  default_type application/json;
                '';
              };
            };
          };

          "www.sharparam.com" = {
            forceSSL = true;
            useACMEHost = "sharparam.com";
            globalRedirect = "sharparam.com";
            redirectCode = 308;
            extraConfig = mkHeaders siteHeaders;
          };
        };
      };
  };
}
