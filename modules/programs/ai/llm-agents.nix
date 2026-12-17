{ __findFile, inputs, ... }:
{
  flake-file.inputs.llm-agents = {
    url = "github:numtide/llm-agents.nix";
    # llm-agents recommends not overriding the nixpkgs input
    # to ensure it matches their CI and cache
    excludeFollow = [ "nixpkgs" ];
  };

  den.default = {
    os = {
      nixpkgs.overlays = [
        inputs.llm-agents.overlays.shared-nixpkgs
      ];
    };

    includes = [ <llm-agents/home-overlay> ];
  };

  den.aspects.llm-agents.provides.home-overlay =
    { home }:
    {
      homeManager.nixpkgs.overlays = [
        inputs.llm-agents.overlays.shared-nixpkgs
      ];
    };
}
