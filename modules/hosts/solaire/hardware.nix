# Hetzner Cloud VM (x86_64).
#
# Hetzner's x86 cloud servers boot with legacy BIOS, but the disk is laid
# out hybrid (BIOS boot partition + ESP) with GRUB installed for both, so
# the same layout keeps working if the server ever boots via UEFI.
{ __findFile, ... }:
{
  den.aspects.solaire = {
    includes = [ <disko> ];

    nixos =
      { modulesPath, ... }:
      {
        imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

        boot = {
          initrd.availableKernelModules = [
            "ahci"
            "xhci_pci"
            "virtio_pci"
            "virtio_scsi"
            "sd_mod"
            "sr_mod"
          ];

          loader.grub = {
            enable = true;
            # disko adds the disk to boot.loader.grub.devices from the EF02
            # partition below.
            efiSupport = true;
            # Don't depend on NVRAM: install to the removable fallback path.
            efiInstallAsRemovable = true;
          };
        };

        # One virtual disk, so scrubs can only detect corruption, not repair
        # it, but that's still worth knowing about.
        services.btrfs.autoScrub = {
          enable = true;
          fileSystems = [ "/" ];
        };

        # Disable copy-on-write for the database subvolume. +C only affects
        # files created after it's set (new files inherit it from the
        # directory), so it must be in place before PostgreSQL first writes
        # here: tmpfiles runs at boot after local filesystems are mounted,
        # and before services start.
        systemd.tmpfiles.settings."10-nocow"."/var/lib/postgresql".h.argument = "+C";

        disko.devices.disk.main = {
          type = "disk";
          device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_137378777";
          content = {
            type = "gpt";
            partitions = {
              bios = {
                size = "1M";
                type = "EF02";
              };
              esp = {
                size = "512M";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              # btrfs with subvolumes split by snapshot policy: @root (which
              # includes /etc, so imperative changes there are captured by
              # its snapshots) and the data subvolumes get snapshotted,
              # while @nix is reproducible and @var-log is disposable.
              #
              # Copy-on-write fragments databases and VM images badly, so
              # /var/lib/postgresql is its own subvolume with copy-on-write
              # disabled (see the tmpfiles rule above). Being a separate
              # subvolume also keeps it out of @var-lib snapshots (snapshots
              # don't descend into other subvolumes): databases are backed
              # up with pg_dump instead. Do the same for any other database
              # or VM image store.
              #
              # TODO: snapshots + off-site backups with services.btrbk
              # (snapshot @root, @home and @var-lib into /.snapshots, then
              # `btrfs send` them somewhere off this disk).
              # Considerations for off-site storage:
              #   - Backblaze B2
              #   - Hetzner Storage Box
              root = {
                size = "100%";
                content = {
                  type = "btrfs";
                  extraArgs = [ "-f" ];
                  subvolumes =
                    let
                      opts = [
                        "compress=zstd"
                        "noatime"
                      ];
                    in
                    {
                      "@root" = {
                        mountpoint = "/";
                        mountOptions = opts;
                      };
                      "@nix" = {
                        mountpoint = "/nix";
                        mountOptions = opts;
                      };
                      "@home" = {
                        mountpoint = "/home";
                        mountOptions = opts;
                      };
                      "@var-lib" = {
                        mountpoint = "/var/lib";
                        mountOptions = opts;
                      };
                      # compress= is filesystem-wide (the first mount's
                      # options apply to every subvolume), so leaving it
                      # out here doesn't turn compression off. Files here
                      # aren't compressed anyway: btrfs never compresses
                      # files with copy-on-write disabled (+C).
                      "@postgresql" = {
                        mountpoint = "/var/lib/postgresql";
                        mountOptions = [ "noatime" ];
                      };
                      "@var-log" = {
                        mountpoint = "/var/log";
                        mountOptions = opts;
                      };
                      "@snapshots" = {
                        mountpoint = "/.snapshots";
                        mountOptions = opts;
                      };
                      "@swap" = {
                        mountpoint = "/.swapvol";
                        swap.swapfile.size = "4G";
                      };
                    };
                };
              };
            };
          };
        };
      };
  };
}
