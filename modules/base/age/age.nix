let
  packages =
    pkgs:
    builtins.attrValues {
      inherit (pkgs)
        age # To get access to age-plugin-tagpq
        rage
        age-plugin-yubikey
        ;
    };
in
{
  den.aspects.base = {
    includes = [
      (
        { home }:
        {
          homeManager =
            { pkgs, ... }:
            {
              home.packages = packages pkgs;
            };
        }
      )
    ];

    os =
      { pkgs, ... }:
      {
        environment.systemPackages = packages pkgs;
      };

    homeManager = {
      home.shellAliases = {
        age = "rage";
      };

      xdg.configFile = {
        "age/recipients/yubikey_5nfc_main_recipient.txt".source =
          ./recipients/yubikey_5nfc_main_recipient.txt;
        "age/recipients/yubikey_5nfc_backup_recipient.txt".source =
          ./recipients/yubikey_5nfc_backup_recipient.txt;
        "age/recipients/yubikey_5cnfc_main_recipient.txt".source =
          ./recipients/yubikey_5cnfc_main_recipient.txt;
        "age/recipients/yubikey_recipients.txt".source = ./recipients/yubikey_recipients.txt;
      };
    };
  };

  # The YubiKey identities are workstation secrets: part of sharparam's
  # opt-in secrets (see users/sharparam/sops.nix).
  den.aspects.sharparam.provides.secrets = {
    homeManager =
      { config, ... }:
      let
        identityDir = "${config.xdg.configHome}/age/identities";
      in
      {
        sops.secrets = {
          "age/identities/yubikey-5nfc-main" = {
            sopsFile = ./secrets.yaml;
            path = "${identityDir}/yubikey_5nfc_main_identity.txt";
          };
          "age/identities/yubikey-5nfc-backup" = {
            sopsFile = ./secrets.yaml;
            path = "${identityDir}/yubikey_5nfc_backup_identity.txt";
          };
          "age/identities/yubikey-5cnfc-main" = {
            sopsFile = ./secrets.yaml;
            path = "${identityDir}/yubikey_5cnfc_main_identity.txt";
          };
        };
      };
  };
}
