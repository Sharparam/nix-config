{
  den.aspects.solaire = {
    nixos = { pkgs, ... }: {
      services.nginx.virtualHosts."gamja.sharparam.com" = {
        forceSSL = true;
        useACMEHost = "sharparam.com";
        root = pkgs.gamja.override {
          gamjaConfig = {
            server = {
              url = "wss://soju.sharparam.com/socket";
              autojoin_disabled = "#gamja";
              auth = "oauth2";
              nick = "Sharparam";
              autoconnect = true;
              ping = 60;
            };
            oauth2 = {
              url = "https://auth.sharparam.com/application/o/gamja";
              client_id = "JfJ4XW2g3MMyWGdoq0EYeq2ghKcvcSyGXosSaOgG";
            };
          };
        };
      };
    };
  };
}
