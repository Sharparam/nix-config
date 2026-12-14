{ config, ... }:
let
  defaultFullName = "Adam Hellberg";
  defaultEmail = "sharparam@sharparam.com";
  _1PasswordPublicKey = config.keys.sharparam.ssh."1password";
  defaultGitSigningKey = "key::${_1PasswordPublicKey}";
  defaultJjSigningKey = _1PasswordPublicKey;
  defaultAuthorizedKeys = [
    _1PasswordPublicKey
  ];
  schema =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options = {
        fullName = mkOption {
          type = types.str;
          default = defaultFullName;
        };
        email = mkOption {
          type = types.str;
          default = defaultEmail;
        };
        git = mkOption {
          default = { };
          type = types.submodule {
            options = {
              signingKey = mkOption {
                type = types.nullOr types.str;
                default = defaultGitSigningKey;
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
                default = defaultJjSigningKey;
              };
            };
          };
        };
        ssh = mkOption {
          default = { };
          type = types.submodule {
            options = {
              publicKey = mkOption {
                type = types.str;
                default = _1PasswordPublicKey;
              };
              authorizedKeys = mkOption {
                type = types.listOf types.str;
                default = defaultAuthorizedKeys;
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
