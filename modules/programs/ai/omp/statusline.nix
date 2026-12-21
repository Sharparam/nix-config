{
  programs.ai.provides.omp = {
    homeManager = {
      # omp's `default` preset with `usage` (5h/weekly quota windows) in place of `cost`.
      # `custom` starts from empty segmentOptions, so the default preset's are repeated here.
      programs.omp.settings.statusLine = {
        preset = "custom";
        leftSegments = [
          "pi"
          "vim"
          "model"
          "mode"
          "collab"
          "stream"
          "path"
          "git"
          "pr"
          "context_pct"
          "usage"
        ];
        rightSegments = [ "session_name" ];
        segmentOptions = {
          model.showThinkingLevel = true;
          path = {
            abbreviate = true;
            maxLength = 40;
            stripWorkPrefix = true;
          };
          git = {
            showBranch = true;
            showStaged = true;
            showUnstaged = true;
            showUntracked = true;
          };
        };
      };
    };
  };
}
