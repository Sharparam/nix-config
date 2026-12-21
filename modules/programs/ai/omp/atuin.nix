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
        inherit (lib) mkIf;
        inherit (pkgs.stdenv.hostPlatform) isDarwin;

        atuin = config.programs.atuin;
        atuinExe = lib.getExe atuin.package;
        daemon = atuin.enable && atuin.daemon.enable;

        # atuin finds omp via PI_CODING_AGENT_DIR (default ~/.omp/agent) and its sessions via
        # PI_CODING_AGENT_SESSION_DIR (default <agent dir>/sessions); ours live in XDG dirs instead.
        # Only the daemon gets these: in omp itself PI_CODING_AGENT_SESSION_DIR acts like
        # --session-dir and would change its session layout.
        daemonEnv = {
          PI_CODING_AGENT_DIR = "${config.xdg.configHome}/omp/agent";
          PI_CODING_AGENT_SESSION_DIR = "${config.xdg.dataHome}/omp/sessions";
        };

        # What `atuin setup` would install for omp: atuin's pi extension, with atuin's absolute path
        # and omp as the author of the commands it records.
        extension = pkgs.runCommand "omp-atuin.ts" { } ''
          substitute ${atuin.package.src}/crates/atuin-common/res/harnesstools/pi/atuin.ts $out \
            --replace-fail 'const ATUIN = "atuin";' ${lib.escapeShellArg "const ATUIN = ${builtins.toJSON atuinExe};"} \
            --replace-fail 'const ATUIN_AUTHOR = "pi";' 'const ATUIN_AUTHOR = "omp";'
        '';
      in
      {
        xdg.configFile = mkIf atuin.enable {
          "omp/agent/extensions/atuin.ts".source = extension;
          # omp reads agent/.mcp.json alongside agent/mcp.json, so mcp.json stays writable for /mcp.
          "omp/agent/.mcp.json".text = builtins.toJSON {
            mcpServers.atuin = {
              type = "stdio";
              command = atuinExe;
              args = [ "mcp" ];
            };
          };
        };

        launchd.agents.atuin-daemon = mkIf (daemon && isDarwin) {
          config.EnvironmentVariables = daemonEnv;
        };
        systemd.user.services.atuin-daemon = mkIf (daemon && !isDarwin) {
          Service.Environment = lib.mapAttrsToList (name: value: "${name}=${value}") daemonEnv;
        };
      };
  };
}
