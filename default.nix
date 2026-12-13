{
  tackOverrides ? { },
  flakeSelf ? null,
}:
let
  rawInputs = (import ./.tack) { overrides = tackOverrides; };
  inputs = rawInputs // {
    self = self';
  };
  self' = outputs // {
    inherit inputs;
    outPath = if flakeSelf != null then flakeSelf.outPath else ./.;
  };

  modules = rawInputs.import-tree ./modules;

  outputs = rawInputs.flake-parts.lib.mkFlake { inherit inputs; } modules;
in
outputs
