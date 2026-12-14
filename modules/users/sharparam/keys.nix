{ lib, ... }:
{
  keys.sharparam = {
    ssh = {
      "1password" = lib.fileContents ./keys/1password.pub;
    };

    gpg = {
      sharparam = {
        fingerprint = "A6B65DCE2EB7BEAE960074E6C58C41E27B00AD04";
        file = ./keys/sharparam.asc;
      };
    };
  };
}
