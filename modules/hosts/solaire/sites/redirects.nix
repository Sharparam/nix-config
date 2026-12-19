{ lib, ... }:
let
  # vhost name -> {
  #   to: host (optionally with a path prefix) to redirect to, keeping the request URI
  #   aliases: extra names for the vhost, sharing its cert (default: none)
  #   code: HTTP status code (default: 308)
  # }
  redirects = {
    "adam.hellberg.family".to = "sharparam.com";
    "adamhellberg.com" = {
      to = "sharparam.com";
      aliases = [ "www.adamhellberg.com" ];
    };
    "adamhellberg.se" = {
      to = "sharparam.com";
      aliases = [ "www.adamhellberg.se" ];
    };
    "rpar.am" = {
      to = "sharparam.com";
      aliases = [
        "sha.rpar.am"
        "www.rpar.am"
      ];
    };
    "sharparam.dev" = {
      to = "sharparam.com";
      aliases = [ "www.sharparam.dev" ];
    };
  };

  mkRedirect =
    {
      to,
      aliases ? [ ],
      code ? 308,
    }:
    {
      serverAliases = aliases;
      forceSSL = true;
      enableACME = true;
      acmeRoot = null; # Disable HTTP-01 webroot
      globalRedirect = to;
      redirectCode = code;
    };
in
{
  den.aspects.solaire = {
    nixos = {
      services.nginx.virtualHosts = lib.mapAttrs (_name: mkRedirect) redirects;
    };
  };
}
