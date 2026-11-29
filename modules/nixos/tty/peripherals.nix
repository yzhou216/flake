{ lib, ... }:
{
  /*
    nixos-facter-modules turns on the graphics stack, hardware.graphics
    with Mesa and the DRM modules of the graphics card in the initrd,
    whenever the hardware report lists a monitor.  The report of a
    virtual machine lists the display of QEMU as one, so a machine
    without a screen would get a graphics stack that nothing uses.  Keep
    it off by default; the graphic directory turns it back on.
  */
  facter.detected.graphics.enable = lib.mkDefault false;

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main.capslock = "leftcontrol";
        "control"."[" = "esc";
      };
    };
  };
}
