{
  den.default = {
    os = {
      services.lorri.enable = true;
    };

    homeManager =
      { pkgs, ... }:
      {
        services.lorri = {
          enable = pkgs.stdenv.hostPlatform.isLinux;
        };
      };
  };
}
