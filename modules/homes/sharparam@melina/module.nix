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
      den.aspects.${username}.provides.secrets

      <desktop>

      <ssh/home>

      <dev>

      <programs/ai/claude>
      <programs/kitty>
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

        # Refresh KDE Plasma's application cache
        home.activation.kbuildsycoca = lib.hm.dag.entryAfter [ "installPackages" "linkGeneration" ] ''
          if [ -x /usr/bin/kbuildsycoca6 ]; then
            run /usr/bin/kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
          fi
        '';

        home.activation.reloadDbus = lib.hm.dag.entryAfter [ "installPackages" "linkGeneration" ] ''
          if [ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v busctl >/dev/null; then
            run busctl --user call org.freedesktop.DBus /org/freedesktop/DBus \
              org.freedesktop.DBus ReloadConfig >/dev/null 2>&1 || true
          fi
        '';

        # Claude Desktop (`claude-desktop` from AUR) registers its global shortcut
        # through the `GlobalShortcuts` portal, but on relaunch it sees the shortcut
        # already listed and skips `BindShortcuts`, so KDE leaves it inactive and
        # the key does nothing.
        home.packages = [
          (pkgs.writeShellScriptBin "claude-desktop" ''
            /usr/bin/qdbus6 org.kde.kglobalaccel /component/com_anthropic_Claude \
              org.kde.kglobalaccel.Component.cleanUp >/dev/null 2>&1 || true
            exec /usr/bin/claude-desktop "$@"
          '')
        ];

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
        home.pointerCursor = {
          size = 24;
          gtk.enable = false;
        };

        programs = {
          bash.package = null;
          bun.enable = true;
          git = {
            settings = {
              core.askPass = "/usr/bin/ksshaskpass";
              credential.helper = "libsecret";
            };
          };
          radicle.enable = true;
        };

        services = {
          radicle.node.enable = true;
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
