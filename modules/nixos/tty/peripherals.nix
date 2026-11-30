{ lib, pkgs, ... }:
{
  /*
    The facter module of nixpkgs turns on the graphics stack,
    hardware.graphics with Mesa and the DRM modules of the graphics card
    in the initrd, whenever the hardware report lists a monitor.  The
    report of a virtual machine lists the display of QEMU as one, so a
    machine without a screen would get a graphics stack that nothing
    uses.  Keep it off by default; the graphic directory turns it back
    on.
  */
  hardware.facter.detected.graphics.enable = lib.mkDefault false;

  /*
    Caps Lock acts as Control, and Control with [ sends Escape, on every
    physical keyboard, from boot.  makima runs without a session type
    in the environment of the user manager of yiyu, and reads that
    environment again every few seconds, so that it follows a graphical
    session that exports one at login.
  */
  services.makima = {
    enable = true;
    user = "yiyu";

    # Wildcard for every keyboard without a configuration of its own
    devices."*".remap = {
      KEY_CAPSLOCK = [ "KEY_LEFTCTRL" ];
      "KEY_LEFTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
      "KEY_RIGHTCTRL-KEY_LEFTBRACE" = [ "KEY_ESC" ];
    };

    # TODO: drop the override once nixpkgs packages a release of makima
    # with the pull requests
    package = pkgs.makima.overrideAttrs (prevAttrs: {
      patches = (prevAttrs.patches or [ ]) ++ [
        # udev_monitor: match every keyboard with a wildcard config file
        (builtins.fetchurl "https://github.com/cyber-sushi/makima/pull/67.diff")
        # udev_monitor: run without a graphical session and follow it later
        (builtins.fetchurl "https://github.com/cyber-sushi/makima/pull/68.diff")
      ];
    });
  };
}
