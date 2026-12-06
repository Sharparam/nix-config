{ __findFile, ... }: {
  den.aspects.sharparam = {
    includes = [
      <nix-allowed-user>
      <nix-trusted-user>
      <den/define-user>
      <den/primary-user>
      (<den/user-shell> "zsh")

      <sharparam/gpg>
      <sharparam/secrets>

      <base>

      <catppuccin>

      <ssh/home>

      <dev>

      <programs/ai/claude>
      <programs/ansible>
      <programs/btop>
      # <programs/filen>
      <programs/glow>
      <programs/helix>
    ];

    provides.to-hosts = {
      includes = [
        <dev>
        <programs/ai/claude>
      ];

      darwin = {
        # TODO: Configure better? Without hardcoding username
        system.defaults.screencapture.location = "/Users/sharparam/Pictures/screenshots/";
      };
    };

    homeManager =
      { lib, pkgs, ... }:
      let
        nproc = lib.meta.getExe' pkgs.coreutils "nproc";
        sessionVariables = {
          ANSIBLE_NOCOWS = 1;
          BROWSER = "firefox";
          CMAKE_GENERATOR = "Ninja";
          DOTNET_CLI_TELEMETRY_OPTOUT = 1;
          MAKEFLAGS = "-j$(${nproc})";
        };
        wallpapers = pkgs.local."sharparam/wallpapers";
      in
      {
        home = {
          inherit sessionVariables;

          file =
            let
              profile = ../../../assets/sharparam/profile.png;
            in
            {
              ".face".source = profile;
              "pictures/profile.png".source = profile;
              "pictures/screenshots/.keep".text = "";
              "pictures/wallpapers/nix.png".source = "${wallpapers}/share/wallpapers/nix-black-4k.png";
              "repos/.keep".text = "";
            };
        };

        systemd.user = { inherit sessionVariables; };
      };
  };
}
