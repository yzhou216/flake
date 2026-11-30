{ config, pkgs, ... }:
{
  # Bootloader
  boot = {
    kernelPackages = pkgs.linuxPackages_testing;

    /*
      Linux 7.4 makes struct mnt_idmap const throughout the VFS, and the
      bcachefs module of bcachefs-tools 1.39.7 does not build against
      it.  Patch the module until nixpkgs packages a release with the
      fix.

      TODO: remove once linuxPackages.bcachefs builds on 7.4 in nixpkgs
    */
    bcachefs.modulePackage =
      (config.boot.kernelPackages.callPackage pkgs.bcachefs-tools.kernelModule { }).overrideAttrs
        (prevAttrs: {
          patches = (prevAttrs.patches or [ ]) ++ [ ./bcachefs-linux-7.4.patch ];
        });

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  zramSwap.enable = true;
}
