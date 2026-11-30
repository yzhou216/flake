{ config, ... }:
let
  cfg = config.boot.bcachefs;
in
{
  /*
    Linux 7.4 makes struct mnt_idmap const throughout the VFS, and the
    bcachefs module of bcachefs-tools 1.39.7 does not build against
    it.  Patch the module until nixpkgs packages a release with the
    fix; the patch leaves older kernels as they are.  nixpkgs marks the
    module broken from 7.4 on, so clear that mark as well, since
    bcachefs-iso does not allow broken packages.

    TODO: remove once linuxPackages.bcachefs builds on 7.4 in nixpkgs,
    along with its imports in the tty directory and in bcachefs-iso
  */
  boot.bcachefs.modulePackage =
    (config.boot.kernelPackages.callPackage cfg.package.kernelModule { }).overrideAttrs
      (prevAttrs: {
        patches = (prevAttrs.patches or [ ]) ++ [ ./bcachefs-linux-7.4.patch ];
        meta = prevAttrs.meta // {
          broken = false;
        };
      });
}
