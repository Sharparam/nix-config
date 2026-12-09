{
  den.aspects.sharparam.provides.secrets = {
    homeManager = { config, ... }: {
      nix.extraOptions = ''
        !include ${config.sops.secrets.nix-access-tokens.path}
      '';
    };
  };
}
