{
  programs.rex = {
    darwin = {
      homebrew.casks = [ "rex-app" ];
    };

    homeManager = {
      xdg.configFile."rex/init.lua".source = ./config/init.lua;
    };
  };
}
