{ __findFile, den, ... }:
let
  username = "sharparam";
  hostname = "melina";
  identifier = "${username}@${hostname}";

  sessionVariables = {
    FLAKE_CONFIG_URI = ''$HOME/repos/github.com/Sharparam/nix-config#homeConfigurations.\"$USER@$HOST\"'';
    GOPATH = "$HOME/.go";
    PERL5LIB = "$HOME/.perl5/lib/perl5\${PERL5LIB:+:\${PERL5LIB}}";
    PERL_LOCAL_LIB_ROOT = "$HOME/.perl5\${PERL_LOCAL_LIB_ROOT:+:\${PERL_LOCAL_LIB_ROOT}}";
    PERL_MB_OPT = ''--install_base \"$HOME/.perl5\"'';
    PERL_MM_OPT = "INSTALL_BASE=$HOME/.perl5";
  };
in
{
  den.homes.x86_64-linux."${identifier}" = { };

  den.aspects."${username}".provides."${hostname}" = {
    includes = [
      den.aspects."sharparam@melina".provides.secrets

      <fonts>

      <ssh/home>

      <dev>

      <programs/_1password>
      <programs/ai/claude>
      <programs/ffmpeg>
      <programs/ghostty>
      <programs/imagemagick>
      <programs/kde-connect>
      <programs/kitty>
      <programs/signal>
      <programs/telegram>
      <programs/zathura>
    ];

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        # https://nix-community.github.io/home-manager/usage/gpu-non-nixos.html#sec-usage-gpu-non-nixos
        targets.genericLinux.enable = true;

        home.sessionVariables = sessionVariables;
        systemd.user.sessionVariables = sessionVariables;

        home.shellAliases = {
          fsi = "dotnet fsi";
          fsharpi = "dotnet fsi";
          zed = "zeditor";
        };

        home.file."${config.programs.gpg.homedir}/gpg-agent.conf".text = ''
          pinentry-program ${lib.getExe pkgs.pinentry-qt}
        '';

        catppuccin.flavor = "macchiato";

        gtk.enable = false;
        home.pointerCursor.gtk.enable = false;

        programs = {
          bash.package = null;
          bun.enable = true;
          ghostty = {
            package = null;
            systemd.enable = false;
          };
          git = {
            settings = {
              core.askPass = "/usr/bin/ksshaskpass";
              credential.helper = "libsecret";
            };
          };
          nushell.package = null;
          vesktop.enable = false;
          zsh = {
            # package = null; # Use Arch Linux package
          };
        };

        xdg.configFile = {
          "zsh/zshrc.d/10-cargo.sh".source = ./zshrc.d/10-cargo.sh;
          "zsh/zshrc.d/10-go.zsh".source = ./zshrc.d/10-go.zsh;
          "zsh/zshrc.d/10-perl5.zsh".source = ./zshrc.d/10-perl5.zsh;
        };

        home.stateVersion = "26.11";
      };
  };
}
