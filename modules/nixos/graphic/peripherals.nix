{ pkgs, ... }:
{
  # Grant uaccess to MTP devices, which systemd only does for adb
  services.udev.packages = [ pkgs.libmtp ];
}
