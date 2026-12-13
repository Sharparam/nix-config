{ __findFile, ... }:
let
  hostname = "NINETECH-617128";
in
{
  den.hosts.aarch64-darwin.${hostname} = {
    users.sharparam = {
      email = "adam.hellberg@ninetech.com";
    };
  };

  den.aspects.${hostname} = {
    includes = [
      <base>
      <catppuccin>
      <fonts>

      <dev>
      <work>

      <programs/_1password>
      <programs/ai/claude>
      <programs/etcher>
      <programs/firefox>
      <programs/ghostty>
      <programs/gitup>
      <programs/google-chrome>
      <programs/kde-connect>
      <programs/obs>
      <programs/proton-drive>
      <programs/rex>
      <programs/signal>
      <programs/skhd>
      <programs/spotify>
      <programs/steermouse>
      <programs/sweet-home3d>
      <programs/tailscale>
      <programs/telegram>
      <programs/xcode>
    ];

    darwin = { pkgs, ... }: {
      system.stateVersion = 7;
      environment.systemPath = [ "/opt/homebrew/bin" ];

      environment.systemPackages = [ pkgs.local.fix-keyboard ];

      homebrew = {
        taps = [
          # {
          #   name = "libkrun/krun";
          #   trusted = true;
          # }
          {
            # Needed for MSSQL MCP
            name = "microsoft/mssql-release";
            trusted = true;
          }
        ];
        brews = [
          "unixodbc" # Needed for MSSQL MCP
          # "libkrun/krun/krunkit"
          "msodbcsql17" # Needed for MSSQL MCP
          "openssl@3" # Needed for msodbcsql17, breaks with newer OpenSSL
        ];
        masApps = {
          "Windows App" = 1295203466;
        };
      };
    };

    provides.to-users = {
      includes = [
        <desktops/paneru>
        <fonts>

        <dev>
        <work>

        <ssh/home>

        <programs/_1password>
        <programs/ai/claude>
        <programs/discord>
        <programs/ffmpeg>
        <programs/ghostty>
        <programs/imagemagick>
        <programs/rex>
      ];

      homeManager = {
        programs.ghostty.settings.font-size = 14;

        # vscode.fhs doesn't work on nix-darwin
        programs.vscode.enable = false;

        home.stateVersion = "26.11";
      };
    };
  };
}
