{
  programs.music-assistant-desktop = {
    homeManager =
      { pkgs, ... }:
      let
        # The app's native (Sendspin) player outputs via cpal/ALSA using Nix's
        # alsa-lib, which only looks for plugins in its own store path. On
        # non-NixOS hosts the system's /etc/alsa/conf.d makes `default` a
        # `pipewire` PCM, so without a Nix-built plugin the device can't be
        # opened and playback is silent. Point it at Nix-built plugins.
        alsaPlugins = pkgs.symlinkJoin {
          name = "music-assistant-alsa-plugins";
          paths = [
            "${pkgs.pipewire}/lib/alsa-lib"
            "${pkgs.alsa-plugins}/lib/alsa-lib"
          ];
        };
        package =
          if pkgs.stdenv.hostPlatform.isLinux then
            pkgs.symlinkJoin {
              name = "music-assistant-desktop-wrapped";
              paths = [ pkgs.music-assistant-desktop ];
              nativeBuildInputs = [ pkgs.makeWrapper ];
              postBuild = ''
                wrapProgram $out/bin/music-assistant-companion \
                  --set-default ALSA_PLUGIN_DIR ${alsaPlugins}
              '';
            }
          else
            pkgs.music-assistant-desktop;
      in
      {
        home.packages = [ package ];
      };
  };
}
