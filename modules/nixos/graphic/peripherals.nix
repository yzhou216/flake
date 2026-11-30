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

    /*
      Caps Lock acts as Control, and Control with [ sends Escape.  makima
      reads only the devices named here, by their exact names, which
      covers the internal keyboard of a laptop; other keyboards keep
      their own layout.  It starts once the graphical session has
      exported its variables to the user manager of yiyu.
    */
    makima = {
      enable = true;
      user = "yiyu";
      devices."AT Translated Set 2 keyboard".remap = {
        KEY_CAPSLOCK = [ "KEY_LEFTCTRL" ];
        "KEY_LEFTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
        "KEY_RIGHTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
      };
    };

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
