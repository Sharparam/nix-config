{ __findFile, ... }:
{
  den.hosts.x86_64-linux.solaire = {
    users = {
      deploy = { };
      sharparam = { };
    };
  };

  den.aspects.solaire = {
    includes = [
      <base>
      <server>
    ];

    nixos = {
      networking = {
        hostName = "solaire";
        domain = "sharparam.net";
      };
    };
  };
}
