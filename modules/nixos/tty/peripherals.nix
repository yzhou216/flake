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

    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main.capslock = "leftcontrol";
          "control"."[" = "esc";
        };
      };
    };
  };

  hardware = {
    bluetooth.enable = true;
    acpilight.enable = true;
  };

  security.rtkit.enable = true;
}
