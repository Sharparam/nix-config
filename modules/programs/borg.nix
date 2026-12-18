{
  programs.borg = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.borgbackup
        pkgs.borgmatic
      ];
    };

    homeManager = { pkgs, ... }: {
      home.packages = [
        pkgs.borgbackup
        pkgs.borgmatic
      ];
    };
  };
}
