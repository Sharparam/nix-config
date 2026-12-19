{ lib, ... }:
let
  # vhost name -> {
  #   to: where to redirect. Either a host (optionally with a path prefix),
  #     which keeps the request URI, or a full URL ("https://..."), which
  #     every request goes to as-is
  #   aliases: extra names for the vhost, sharing its cert (default: none)
  #   code: HTTP status code (default: 308)
  #   acmeHost: name of an existing cert to use (e.g. "sharparam.com" for the
  #     wildcard), instead of issuing one for this vhost (default: null)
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
    "www.hellberg.family" = {
      to = "hellberg.family";
      acmeHost = "hellberg.family";
    };
    "www.sharparam.org" = {
      to = "sharparam.org";
      acmeHost = "sharparam.org";
    };
    "photos.sharparam.com" = {
      to = "https://www.flickr.com/photos/sharparam";
      acmeHost = "sharparam.com";
      code = 302;
    };
    "pronouns.sharparam.com" = {
      to = "https://pronouns.cc/@Sharparam";
      acmeHost = "sharparam.com";
      code = 302;
    };
  };

  mkRedirect =
    {
      to,
      aliases ? [ ],
      code ? 308,
      acmeHost ? null,
    }:
    {
      serverAliases = aliases;
      forceSSL = true;
    }
    // (
      if lib.hasInfix "://" to then
        {
          locations."/".return = "${toString code} ${to}";
          # Only used for the HTTP -> HTTPS redirect
          redirectCode = 308;
        }
      else
        {
          globalRedirect = to;
          redirectCode = code;
        }
    )
    // (
      if acmeHost != null then
        { useACMEHost = acmeHost; }
      else
        {
          enableACME = true;
          acmeRoot = null; # Disable HTTP-01 webroot
        }
    );
in
{
  den.aspects.solaire = {
    nixos = {
      services.nginx.virtualHosts = lib.mapAttrs (_name: mkRedirect) redirects;
    };
  };
}
