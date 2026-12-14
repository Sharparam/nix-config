{ __findFile, ... }:
{
  den.hosts.x86_64-linux.solaire = {
    users = {
      sharparam = { };
    };
  };

  den.aspects.solaire = {
    includes = [
      <base>
    ];

    nixos = {
      networking = {
        hostName = "solaire";
        domain = "sharparam.net";
      };
    };
  };
}
