{ lib, ... }:
let
  # vhost name -> {
  #   to: host (optionally with a path prefix) to redirect to, keeping the request URI
  #   aliases: extra names for the vhost, sharing its cert (default: none)
  #   code: HTTP status code (default: 308)
  # }
  redirects = {
    "adam.hellberg.family".to = "sharparam.com";
    "adamhellberg.se".to = "sharparam.com";
    "rpar.am" = {
      to = "sharparam.com";
      aliases = [ "sha.rpar.am" ];
    };
    "sharparam.dev".to = "sharparam.com";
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
