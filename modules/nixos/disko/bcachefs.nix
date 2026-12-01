{ lib, ... }:
{
  imports = [ ./image-builder.nix ];

  disko.devices = {
    disk.disk1 = {
      device = lib.mkDefault "/dev/nvme0n1";
      type = "disk";
      /*
        `imageSize` is only used by the disko image builder
        (e.g. `vmWithDisko`); real hardware ignores this and sizes the
        disk from whatever device it lands on.  After the ESP and swap,
        80G leaves about 47G for the root of the image, room for the
        closure of galago, and the image file is sparse.
      */
      imageSize = "80G";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "512M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              # Keep the random seed of systemd-boot from other users
              mountOptions = [ "umask=0077" ];
            };
          };
          plainSwap = {
            size = "32G";
            content = {
              type = "swap";
              discardPolicy = "both";
              resumeDevice = true;
            };
          };
          root = {
            size = "100%";
            content = {
              type = "bcachefs";
              filesystem = "mounted_subvolumes";
            };
          };
        };
      };
    };

    bcachefs_filesystems.mounted_subvolumes = {
      type = "bcachefs_filesystem";
      extraFormatArgs = [ "--compression=zstd" ];

      subvolumes = {
        /*
          Without `noatime`, reading a file updates the access time in
          its inode, and each snapshot keeps the inode as it was.
          Unlike the options of bcachefs itself, which apply to the
          whole filesystem, `noatime` applies to each mount on its own.
        */
        "@" = {
          mountpoint = "/";
          mountOptions = [ "noatime" ];
        };

        "@nix" = {
          mountpoint = "/nix";
          mountOptions = [ "noatime" ];
        };

        "@home" = {
          mountpoint = "/home";
          mountOptions = [ "noatime" ];
        };

        /*
          Unmounted subvolumes take no mount options.  `.snapshots` is
          where snapper keeps the snapshots of `/home/yiyu`.
        */
        "@home/yiyu" = { };
        "@home/yiyu/.snapshots" = { };

        /*
          Snapshots leave nested subvolumes out, so directories whose
          contents come and go would otherwise hold deleted files on
          disk for as long as snapper keeps a snapshot of them.
        */
        "@home/yiyu/Downloads" = { };
        "@home/yiyu/.cache" = { };
        "@home/yiyu/.local/share/containers" = { };
      };
    };
  };

  services = {
    # Verify the checksums of all data once a month
    bcachefs.autoScrub.enable = true;

    # Snapshots of /home/yiyu, kept in its .snapshots subvolume
    snapper.configs.home = {
      SUBVOLUME = "/home/yiyu";
      FSTYPE = "bcachefs";
      ALLOW_USERS = [ "yiyu" ];
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;

      # Keep one day of hourly and three days of daily snapshots
      TIMELINE_LIMIT_HOURLY = 24;
      TIMELINE_LIMIT_DAILY = 3;
      TIMELINE_LIMIT_MONTHLY = 0;
      TIMELINE_LIMIT_YEARLY = 0;
    };
  };

  /*
    disko creates the nested subvolumes, and the directories above them,
    owned by root.  Hand them to their user; `Downloads` is handed over
    by the rule for rqbit.
  */
  systemd.tmpfiles.settings."10-home-subvolumes" =
    lib.genAttrs
      [
        "/home/yiyu/.cache"
        "/home/yiyu/.local"
        "/home/yiyu/.local/share"
        "/home/yiyu/.local/share/containers"
      ]
      (_: {
        d = {
          user = "yiyu";
          group = "users";
          mode = "0700";
        };
      });
}
