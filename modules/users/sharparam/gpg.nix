{ config, ... }:
let
  key = config.keys.sharparam.gpg.sharparam;
in
{
  den.aspects.sharparam.provides.gpg = {
    homeManager = {
      programs.gpg = {
        publicKeys = [
          {
            source = key.file;
            trust = "ultimate";
          }
        ];
        settings =
          let
            prefixed = "0x${key.keyId}";
          in
          {
            default-key = prefixed;
            trusted-key = prefixed;
          };
      };
    };
  };
}
