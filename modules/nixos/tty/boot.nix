{ pkgs, ... }:
{
  # Bootloader
  boot = {
    kernelPackages = pkgs.linuxPackages_testing;

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  zramSwap.enable = true;
}
