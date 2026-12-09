{
  den.aspects.base = {
    homeManager =
      { config, lib, ... }:
      let
        inherit (lib) mkIf mkOrder;
        cfg = config.programs.fzf;
      in
      {
        programs.fzf =
          let
            fd = "fd";
          in
          {
            enable = true;
            defaultCommand = "${fd} --type f --hidden --exclude \".git\"";
            changeDirWidget.command = "${fd} --type d --hidden --exclude \".git\"";
            fileWidget.command = "${fd} --type f --hidden --exclude \".git\"";
            historyWidget.command = ""; # We use atuin instead
            tmux.enableShellIntegration = true;
          };

        programs.zsh.initContent = mkIf cfg.enableZshIntegration (
          mkOrder 911 ''
            bindkey -M emacs '^F' fzf-file-widget
            bindkey -M vicmd '^F' fzf-file-widget
            bindkey -M viins '^F' fzf-file-widget
          ''
        );
      };
  };
}
