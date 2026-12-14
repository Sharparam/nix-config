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

    homeManager =
      {
        config,
        lib,
        user,
        ...
      }:
      let
        inherit (config.xdg) configHome;
        identityDir = "${configHome}/age/identities";
      in
      lib.mkMerge [
        {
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
        }
        (lib.mkIf (user.userName == "sharparam") {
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
        })
      ];
  };
}
