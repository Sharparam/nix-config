{ lib, ... }:
{
  keys.sharparam = {
    ssh = {
      "1password" = lib.fileContents ./keys/1password.pub;
      yubikey-5nfc-main = lib.fileContents ./keys/yubikey_5nfc_main.pub;
      yubikey-5nfc-backup = lib.fileContents ./keys/yubikey_5nfc_backup.pub;
      yubikey-5cnfc-main = lib.fileContents ./keys/yubikey_5cnfc_main.pub;
      yubikey-gpg = lib.fileContents ./keys/yubikey_gpg.pub;
    };

    gpg = {
      sharparam = {
        fingerprint = "A6B65DCE2EB7BEAE960074E6C58C41E27B00AD04";
        file = ./keys/sharparam.asc;
      };
    };
  };
}
