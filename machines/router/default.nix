{ ... }:
{
  imports = [
    ../../modules/nixos/tty
    ../../modules/nixos/disko/bcachefs.nix
  ];

  services.dnsmasq.enable = true;
  networking.hostName = "router";

  /*
    Caps Lock acts as Control, and Control with [ sends Escape, on every
    keyboard.  galago does the same with makima, which needs a graphical
    session that router does not have.
  */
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

  # Release of the first install, for the defaults of stateful data
  system.stateVersion = "23.11";
}
