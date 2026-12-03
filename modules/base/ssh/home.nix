{
  den.aspects.ssh.provides.home = {
    homeManager = {
      programs.ssh = {
        settings = {
          router = {
            header = "Host 10.1.0.1 router";
            Hostname = "router.home.sharparam.net";
            User = "sharparam";
            PasswordAuthentication = false;
          };
          switch = {
            header = "Host 10.1.0.2 switch switch01";
            Hostname = "switch01.home.sharparam.net";
            User = "root";
            PasswordAuthentication = false;
          };
          ap = {
            header = "Host 10.1.0.3 ap ap01";
            Hostname = "ap01.home.sharparam.net";
            User = "root";
            PasswordAuthentication = false;
          };
        };
      };
    };
  };
}
