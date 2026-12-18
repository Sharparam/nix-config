# Off-site backups of solaire to a Hetzner Storage Box with borgmatic.
#
# Uses sops secrets:
#  - `borg/passphrase`: repository passphrase
#  - `borg/ssh-key`: private SSH key authorised on the Storage Box sub-account
#
# Runs daily via borgmatic.timer
# Manual run: `sudo systemctl start borgmatic`
# List archives: `sudo borgmatic list`.
{
  den.aspects.solaire.nixos =
    { config, pkgs, ... }:
    let
      user = "u564998-sub6";
      host = "${user}.your-storagebox.de"; # siegward
      port = 23;
      passphrase = config.sops.secrets."borg/passphrase".path;
      sshKey = config.sops.secrets."borg/ssh-key".path;
    in
    {
      sops.secrets = {
        "borg/passphrase".sopsFile = ./secrets.yaml;
        "borg/ssh-key".sopsFile = ./secrets.yaml;
      };

      # Fingerprint: SHA256:XqONwb1S0zuj5A1CDxpOSuD2hnAArV1A3wKY7Z3sdgM
      programs.ssh.knownHosts.siegward = {
        hostNames = [ "[${host}]:${toString port}" ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs";
      };

      services.borgmatic = {
        enable = true;
        settings = {
          repositories = [
            {
              label = "siegward";
              # Created once with `borgmatic repo-create --encryption repokey-blake2`.
              path = "ssh://${user}@${host}:${toString port}/./borg";
            }
          ];
          remote_path = "borg-1.4";
          ssh_command = "${pkgs.openssh}/bin/ssh -i ${sshKey} -o IdentitiesOnly=yes";
          encryption_passcommand = "${pkgs.coreutils}/bin/cat ${passphrase}";

          # @root and @nix are rebuilt from this repo, and @var-log is
          # disposable. @postgresql is a nested subvolume, so it doesn't appear
          # in the /var/lib snapshot; databases will need a dump hook instead
          # (postgresql_databases) once PostgreSQL is running.
          source_directories = [
            "/home"
            "/var/lib"
          ];
          one_file_system = true;
          exclude_caches = true;
          exclude_patterns = [
            "/home/*/.cache"
            "/var/lib/systemd/coredump"
          ];

          # Back up read-only btrfs snapshots of the subvolumes above, so files
          # can't change halfway through a run. Archives still keep the
          # original paths.
          btrfs.btrfs_command = "${pkgs.btrfs-progs}/bin/btrfs";

          compression = "auto,zstd";
          archive_name_format = "{hostname}-{now:%Y-%m-%dT%H:%M:%S}";

          keep_daily = 7;
          keep_weekly = 5;
          keep_monthly = 12;

          checks = [
            {
              name = "repository";
              frequency = "2 weeks";
            }
            {
              name = "archives";
              frequency = "2 weeks";
            }
          ];
        };
      };

      # creating and deleting btrfs snapshots needs CAP_SYS_ADMIN.
      systemd.services.borgmatic.serviceConfig = {
        CapabilityBoundingSet = [ "CAP_SYS_ADMIN" ];
        # The upstream unit loads a `borgmatic.pw` systemd credential, which we
        # don't use (the passphrase comes from sops); an empty value clears it.
        LoadCredentialEncrypted = "";
      };
    };
}
