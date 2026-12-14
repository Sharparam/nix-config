{
  den.aspects.solaire = {
    nixos = {
      sops.secrets = {
        "users/sharparam/hashed-password" = {
          sopsFile = ./secrets.yaml;
          neededForUsers = true;
        };
      };
    };
  };
}
