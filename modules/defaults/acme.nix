{ lib, ... }:
let
  inherit (lib) mkDefault;
in
{
  den.default = {
    nixos = {
      security.acme = {
        acceptTerms = true;
        defaults.email = mkDefault "letsencrypt@sharparam.com";
      };
    };
  };
}
