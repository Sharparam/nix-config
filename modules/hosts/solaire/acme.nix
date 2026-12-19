# https://go-acme.github.io/lego/dns/cloudflare/
{
  den.aspects.solaire = {
    nixos =
      { config, ... }:
      {
        sops.secrets."acme/cloudflare/dns-api-token".sopsFile = ./secrets.yaml;

        security.acme.defaults = {
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          credentialFiles = {
            CLOUDFLARE_DNS_API_TOKEN_FILE = config.sops.secrets."acme/cloudflare/dns-api-token".path;
          };
        };
      };
  };
}
