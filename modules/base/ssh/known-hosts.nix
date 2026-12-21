{ lib, ... }:
let
  pinned = {
    "solaire.sharparam.net" = map (type: ../../hosts/solaire/keys/ssh_host_${type}_key.pub) [
      "mldsa44-ed25519"
      "ed25519"
      "rsa"
    ];
  };

  # "<type> <base64>", strip any comment
  keyOf =
    file:
    lib.concatStringsSep " " (lib.take 2 (lib.splitString " " (lib.trim (builtins.readFile file))));

  lines = lib.concatLists (
    lib.mapAttrsToList (host: files: map (file: "${host} ${keyOf file}") files) pinned
  );
in
{
  den.aspects.ssh.homeManager = {
    home.file.".ssh/known_hosts.managed".text = lib.concatLines lines;
  };
}
