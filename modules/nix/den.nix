{
  inputs,
  den,
  ...
}:
{
  _module.args.__findFile = den.lib.__findFile;

  imports = [
    (inputs.den.flakeModules.dendritic or { })
  ];

  # other inputs may be defined at a module using them.
  # Does not have nixpkgs input(?)
  flake-file.inputs.den.url = "github:denful/den/v0.21.0";

  # Adopt den's post-v0.20 behaviour now.
  # Remove when den drops transition defaults (2027-01-01).
  # See: https://github.com/denful/den/issues/694
  den.migrations.user-host-content.acknowledged = true;

  den.default.includes = [
    den.provides.inputs'
    den.provides.self'
  ];

  den.schema.host = {
    includes = [
      den.provides.mutual-provider
    ];
  };
}
