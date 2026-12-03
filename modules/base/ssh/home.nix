{
  den.aspects.ssh.provides.home = {
    homeManager = {
      programs.ssh = {
        settings = {
          router = {
            header = "Host 10.1.0.1 router.home.arpa router";
            Hostname = "router.home.sharparam.net";
            User = "sharparam";
            PasswordAuthentication = false;
          };
          switch = {
            header = "Host 10.1.0.2 switch";
            Hostname = "switch01.home.sharparam.net";
            User = "root";
            PasswordAuthentication = false;
          };
          ap = {
            header = "Host 10.1.0.3 ap";
            Hostname = "ap01.home.sharparam.net";
            User = "root";
            PasswordAuthentication = false;
          };
        };
      };
    };
  };
}
