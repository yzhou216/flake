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
      Caps Lock acts as Control, and Control with [ sends Escape, on every
      physical keyboard.  makima starts once the graphical session has
      exported its variables to the user manager of yiyu, so the console
      has no remapping before the first graphical login after boot.
    */
    makima = {
      enable = true;
      user = "yiyu";

      # Wildcard for every keyboard without a configuration of its own
      devices."*".remap = {
        KEY_CAPSLOCK = [ "KEY_LEFTCTRL" ];
        "KEY_LEFTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
        "KEY_RIGHTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
      };

      # TODO: drop the override once nixpkgs packages a release of makima
      # with the pull request
      package = pkgs.makima.overrideAttrs (prevAttrs: {
        patches = (prevAttrs.patches or [ ]) ++ [
          # udev_monitor: match every keyboard with a wildcard config file
          (builtins.fetchurl "https://github.com/cyber-sushi/makima/pull/67.diff")
        ];
      });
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
