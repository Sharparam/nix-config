{
  __findFile,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) mkDefault;
  substituters = [ "https://claude-code.cachix.org" ];
  trusted-public-keys = [ "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk=" ];
  nix.settings = {
    inherit substituters trusted-public-keys;
  };
in
{
  flake-file.inputs.claude-code = {
    url = "github:sadjow/claude-code-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  programs.ai.provides.claude =
    let
      overlay = inputs.claude-code.overlays.default;
    in
    {
      includes = [
        (<den/unfree> [
          "claude-code"
          "claude-code-bin"
        ])
        (
          { home }:
          {
            homeManager.nixpkgs.overlays = [ overlay ];
          }
        )

        <programs/ai/ax>
      ];

      os = {
        inherit nix;

        nixpkgs.overlays = [ overlay ];
      };

      darwin = {
        nixpkgs.overlays = [ overlay ];
        homebrew.casks = [ "claude" ];
      };

      homeManager =
        { config, pkgs, ... }:
        {
          inherit nix;

          programs.claude-code = {
            enable = true;
            package = pkgs.claude-code;
            configDir = mkDefault "${config.xdg.configHome}/claude";
            # Having it mutable makes it less Nix-y, but commands like /effort requires modifying the settings file,
            # and Claude Code refuses to follow proper XDG standards and keep application state in the proper place.
            mutableSettings = mkDefault true;
            settings = {
              agentPushNotifEnabled = mkDefault true;
              editorMode = mkDefault "vim";
              inputNeededNotifEnabled = mkDefault true;
              tui = mkDefault "fullscreen";
              attribution = mkDefault false;
              permissions = {
                allow = [
                  "Bash(date:*)"
                  "Bash(echo:*)"
                  "Bash(cat:*)"
                  "Bash(ls:*)"
                  # GSD
                  # "Bash(mkdir:*)"
                  "Bash(wc:*)"
                  "Bash(head:*)"
                  "Bash(tail:*)"
                  "Bash(sort:*)"
                  "Bash(grep:*)"
                  "Bash(tr:*)"
                  # GSD
                  # "Bash(git add:*)"
                  # "Bash(git commit:*)"
                  # "Bash(git status:*)"
                  # "Bash(git log:*)"
                  # "Bash(git diff:*)"
                  # "Bash(git tag:*)"
                  # Work stuff
                  "mcp__mssql__query_sql"
                  "mcp__mssql-prod__query_sql"
                ];

                deny = [
                  "Read(.env)"
                  "Read(.env.*)"
                  "Read(**/secrets/*)"
                  "Read(**/*credential*)"
                  "Read(**/*.age)"
                  "Read(**/*.pem)"
                  "Read(**/*.key)"
                ];
              };
              statusLine = {
                type = "command";
                command = "${./statusline-command.sh}";
              };
              extraKnownMarketplaces = {
                "claude-plugins-official".source = {
                  source = "github";
                  repo = "anthropics/claude-plugins-official";
                };
              };
            };
          };
        };
    };
}
