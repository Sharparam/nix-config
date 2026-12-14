let
  schema =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options = {
        fullName = mkOption {
          type = types.nullOr types.str;
          default = null;
        };
        email = mkOption {
          type = types.nullOr types.str;
          default = null;
        };
        git = mkOption {
          default = { };
          type = types.submodule {
            options = {
              signingKey = mkOption {
                type = types.nullOr types.str;
                default = null;
              };
            };
          };
        };
        jujutsu = mkOption {
          default = { };
          type = types.submodule {
            options = {
              signingKey = mkOption {
                type = types.nullOr types.str;
                default = null;
              };
            };
          };
        };
        ssh = mkOption {
          default = { };
          type = types.submodule {
            options = {
              publicKey = mkOption {
                type = types.nullOr types.str;
                default = null;
              };
              authorizedKeys = mkOption {
                type = types.listOf types.str;
                default = [ ];
              };
            };
          };
        };
      };
    };
in
{
  den.schema.user = schema;
  den.schema.home = schema;
}
