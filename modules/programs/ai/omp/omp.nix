{
  programs.ai.provides.omp = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.programs.omp;
        settingsFormat = pkgs.formats.yaml { };

        # omp does path.join(homedir, PI_CONFIG_DIR), so this must be relative to $HOME.
        # It never reads XDG_CONFIG_HOME on its own.
        configDir = lib.removePrefix "${config.home.homeDirectory}/" "${config.xdg.configHome}/omp";

        sessionVariables = {
          PI_CONFIG_DIR = configDir;
        };

        unwrapped = pkgs.llm-agents.omp;

        settingsOverlay = settingsFormat.generate "omp-nix-settings.yml" cfg.settings;

        # Set PI_CONFIG_DIR in the wrapper too, so it applies even when omp is started outside a shell.
        # --set-default so it can still be overridden from the environment.
        # --prefix PI_CONFIG_FILES so overlays from the environment load after (and override) ours.
        package = pkgs.symlinkJoin {
          name = "omp-${unwrapped.version}";
          paths = [ unwrapped ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/omp \
              --set-default PI_CONFIG_DIR ${lib.escapeShellArg configDir} \
              --prefix PI_CONFIG_FILES : ${settingsOverlay}
          '';
          inherit (unwrapped) meta;
          passthru = (unwrapped.passthru or { }) // {
            inherit unwrapped;
          };
        };
      in
      {
        options.programs.omp.settings = lib.mkOption {
          inherit (settingsFormat) type;
          default = { };
          description = ''
            omp settings, loaded as a read-only overlay above the mutable agent/config.yml
            (via PI_CONFIG_FILES in the wrapper). Settings set here can't be changed from /settings.
          '';
        };

        config = {
          programs.omp.settings = {
            # Updates come from nix, so the startup update check/notification is just noise.
            startup.checkUpdate = false;
          };

          home.packages = [ package ];

          home.sessionVariables = sessionVariables;
          programs.zsh.sessionVariables = sessionVariables;

          # Some tools hardcode omp's default agent dir (~/.omp/agent) instead of honoring PI_CONFIG_DIR,
          # e.g. Tern's disassembler database store.
          home.file.".omp/agent".source =
            config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/omp/agent";

          # omp only uses $XDG_{DATA,STATE,CACHE}_HOME/omp if the directory already exists
          # (this is all that `omp init-xdg` does); otherwise it puts everything under PI_CONFIG_DIR.
          # also pre-create PI_CONFIG_DIR/agent, which first-run setup expects to exist.
          home.activation.ompXdgDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p \
              ${lib.escapeShellArg "${config.xdg.configHome}/omp/agent"} \
              ${lib.escapeShellArg "${config.xdg.dataHome}/omp"} \
              ${lib.escapeShellArg "${config.xdg.stateHome}/omp"} \
              ${lib.escapeShellArg "${config.xdg.cacheHome}/omp"}
          '';
        };
      };
  };
}
