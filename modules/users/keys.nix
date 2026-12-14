{ lib, ... }:
let
  inherit (lib) mkOption types;

  sshKey = types.strMatching (
    "(ssh-(ed25519|rsa)|ecdsa-sha2-nistp(256|384|521)"
    + "|sk-ssh-ed25519@openssh\\.com|sk-ecdsa-sha2-nistp256@openssh\\.com)"
    + " [A-Za-z0-9+/]+=*( .*)?"
  );

  # Native X25519 recipients and plugin recipients (e.g. age1yubikey1...).
  ageRecipient = types.strMatching "age1[0-9a-z]+";

  gpgKey = types.submodule (
    { config, ... }:
    {
      options = {
        fingerprint = mkOption {
          # v4 fingerprints are 40 hex digits, v5/v6 are 64.
          type = types.strMatching "[0-9A-F]{40}|[0-9A-F]{64}";
          description = "Primary key fingerprint, uppercase hex without spaces.";
        };
        keyId = mkOption {
          type = types.strMatching "[0-9A-F]{16}";
          # v4 key IDs are the last 16 digits of the fingerprint, v5/v6 the first 16.
          default =
            let
              fpr = config.fingerprint;
              len = lib.stringLength fpr;
            in
            if len == 40 then lib.substring 24 16 fpr else lib.substring 0 16 fpr;
          defaultText = lib.literalMD "derived from `fingerprint`";
          description = "Long key ID of the primary key, uppercase hex without `0x`.";
        };
        file = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "ASCII-armored public key, for importing the key.";
        };
      };
    }
  );

  keysOf =
    type: description:
    mkOption {
      type = types.attrsOf type;
      default = { };
      inherit description;
    };
in
{
  # Registry of public keys: `config.keys.<user>.<type>.<name>`.
  # Users fill it in from their own folders, e.g. `sharparam/keys.nix`.
  options.keys = mkOption {
    description = "Public keys by user, key type and key name.";
    default = { };
    type = types.attrsOf (
      types.submodule {
        options = {
          ssh = keysOf sshKey "SSH public keys.";
          age = keysOf ageRecipient "age recipients.";
          gpg = keysOf gpgKey "GPG (OpenPGP) public keys.";
        };
      }
    );
  };
}
