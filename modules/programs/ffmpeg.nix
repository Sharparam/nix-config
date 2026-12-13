{
  programs.ffmpeg = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.ffmpeg-full ];
      };
  };
}
