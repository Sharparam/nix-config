{
  den.aspects.solaire = {
    nixos =
      { pkgs, ... }:
      {
        services.nginx.virtualHosts."element.sharparam.com" = {
          forceSSL = true;
          useACMEHost = "sharparam.com";
          root = pkgs.element-web.override {
            conf = {
              default_server_config."m.homeserver" = {
                base_url = "https://sharparam.com";
                server_name = "sharparam.com";
              };
              branding = {
                auth_header_logo_url = "https://avatars.githubusercontent.com/u/551094?s=400&v=4";
                auth_footer_links = [
                  {
                    text = "Sharparam";
                    url = "https://sharparam.com";
                  }
                  {
                    text = "GitHub";
                    url = "https://github.com/Sharparam";
                  }
                ];
              };
              default_theme = "dark";
              show_labs_settings = true;
              setting_defaults."UIFeature.registration" = false;
            };
          };
          # Headers recommended by Element's docs
          extraConfig = ''
            add_header X-Frame-Options SAMEORIGIN always;
            add_header X-Content-Type-Options nosniff always;
            add_header X-XSS-Protection "1; mode=block" always;
            add_header Content-Security-Policy "frame-ancestors 'self'" always;
          '';
        };
      };
  };
}
