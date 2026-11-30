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

  # TODO: migrate to makima (https://github.com/cyber-sushi/makima) once it
  # can remap every keyboard (https://github.com/cyber-sushi/makima/pull/67);
  # the port is on the graphic/makima branch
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
