{ pkgs, ... }:
{
  services = {
    pipewire.alsa = {
      enable = true;
      support32Bit = true;
    };

    # Common UNIX Printing System
    printing.enable = true;

    # Touchpad support (enabled default in most desktopManager)
    libinput.enable = true;

    # Grant uaccess to MTP devices, which systemd only does for adb
    udev.packages = [ pkgs.libmtp ];
  };

  hardware = {
    bluetooth.enable = true;
    acpilight.enable = true;
  };

  security.rtkit.enable = true;

  # Access to the backlight and the GPU devices
  users.users.yiyu.extraGroups = [ "video" ];
}
