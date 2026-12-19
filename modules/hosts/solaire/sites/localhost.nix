{
  den.aspects.solaire = {
    nixos = {
      services.nginx.virtualHosts.localhost = {
        default = true;
        listen = [
          {
            addr = "127.0.0.1";
            port = 80;
          }
          {
            addr = "[::1]";
            port = 80;
          }
        ];
        rejectSSL = true;
        locations."/" = {
          return = "200 '<!DOCTYPE html><html><body><h1>It works!</h1></body></html>'";
          extraConfig = ''
            default_type text/html;
          '';
        };
      };
    };
  };
}
