{
  inputs,
  den,
  lib,
  ...
}:
let
  nixClass =
    { class, aspect-chain }:
    den.batteries.forward {
      each = [
        "nixos"
        "darwin"
        "homeManager"
      ];
      fromClass = _: "nix";
      intoClass = lib.id;
      intoPath = _: [
        "nix"
        "settings"
      ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };

  # WORKAROUND (den v0.19.0): the `inputs'`/`self'` batteries' `{ user, host }`
  # include is unguarded, so in a standalone `user@host` home (which now binds a
  # synthetic host and user) it fires alongside the `{ home }` include and
  # `_module.args.inputs'` gets defined twice. Only run it for real hosts,
  # matching the `? class` guards den already has on the other branches.
  # Remove once fixed upstream.
  guardUserInclude =
    battery:
    battery
    // {
      includes = map (
        inc:
        let
          args = if lib.isFunction inc then lib.functionArgs inc else { };
        in
        if args ? user && args ? host then
          { user, host }: if host ? class then inc { inherit user host; } else { }
        else
          inc
      ) battery.includes;
    };
in
{
  _module.args.__findFile = den.lib.__findFile;

  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
  ];

  # other inputs may be defined at a module using them.
  # Does not have nixpkgs input(?)
  flake-file.inputs.den.url = "github:vic/den/v0.20.0";

  den.default.includes = [
    (guardUserInclude den.provides.inputs')
    (guardUserInclude den.provides.self')
  ];

  den.schema.host = {
    includes = [
      den.provides.mutual-provider
    ];
  };

  den.schema.user = {
    includes = [
      nixClass
    ];
  };
}
