{
  programs.ai.provides.ax = {
    os = { pkgs, ... }: {
      environment.systemPackages = [ pkgs.llm-agents.ax ];
    };

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.llm-agents.ax ];
    };
  };
}
