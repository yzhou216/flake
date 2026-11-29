{ pkgs, lib, ... }:
{
  /*
    The image builder VM of disko boots with a kernel module tree that
    holds the in-tree modules, and the out-of-tree ZFS module when the
    configuration uses ZFS, but not bcachefs, which nixpkgs ships out of
    tree as pkgs.linuxPackages.bcachefs
    (https://github.com/nix-community/disko/issues/1151).  Merge it
    into the module tree, which also regenerates modules.dep, so that
    the builder can load it.  Once
    https://github.com/nix-community/disko/pull/1159 is merged, disko
    does this itself, and only the kernel needs setting here.

    The builder only formats the disk and copies the system into it,
    so it boots the default kernel of nixpkgs rather than the release
    candidate in `boot.kernelPackages`, which disko boots by default
    and on which nixpkgs often marks the bcachefs module broken.
  */
  disko.imageBuilder = {
    extraRootModules = [ "bcachefs" ];
    kernelPackages = lib.mkDefault (
      pkgs.linuxPackages
      // {
        kernel = pkgs.linuxPackages.kernel // {
          modules = pkgs.aggregateModules [
            pkgs.linuxPackages.kernel.modules
            pkgs.linuxPackages.bcachefs
          ];
        };
      }
    );
  };
}
