let
  logLevel = "warn";
in
{
  den.aspects.base = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        inherit (lib) mkDefault mkIf;
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
      in
      {
        programs.atuin = {
          enable = true;
          enableZshIntegration = true;
          # Daemon support is only in unstable
          daemon = {
            enable = true;
            inherit logLevel;
          };
          settings = {
            auto_sync = true;
            dialect = "uk";
            enter_accept = true;
            filter_mode = "global";
            filter_mode_shell_up_key_binding = "session";
            keymap_mode = "auto";
            search_mode = "daemon-fuzzy";
            sync_address = "https://atuin.sharparam.com";
            logs = {
              level = logLevel;
            };
            output = {
              enabled = mkDefault true;
              max_disk_usage = mkDefault "1GB";
            };
            pty_proxy = {
              enabled = mkDefault true;
            };
            threads = {
              enabled = mkDefault true;
            };
            tmux = {
              enabled = mkDefault true;
            };
          };
        };
        launchd.agents.atuin-daemon = mkIf isDarwin {
          config.EnvironmentVariables.CLAUDE_CONFIG_DIR = config.programs.claude-code.configDir;
        };
        systemd.user.services.atuin-daemon = mkIf (!isDarwin) {
          Service.Environment = [ "CLAUDE_CONFIG_DIR=${config.programs.claude-code.configDir}" ];
        };
        programs.claude-code.settings =
          let
            atuin = lib.getExe config.programs.atuin.package;
          in
          {
            hooks = {
              PostToolUse = [
                {
                  hooks = [
                    {
                      command = "${atuin} hook claude-code";
                      type = "command";
                    }
                  ];
                  matcher = "^Bash$";
                }
              ];
              PostToolUseFailure = [
                {
                  hooks = [
                    {
                      command = "${atuin} hook claude-code";
                      type = "command";
                    }
                  ];
                  matcher = "^Bash$";
                }
              ];
              PreToolUse = [
                {
                  hooks = [
                    {
                      command = "${atuin} hook claude-code";
                      type = "command";
                    }
                  ];
                  matcher = "^Bash$";
                }
              ];
              SessionStart = [
                {
                  hooks = [
                    {
                      command = "${atuin} hook claude-code";
                      type = "command";
                    }
                  ];
                  matcher = ".*";
                }
              ];
            };
          };
      };
  };
}
