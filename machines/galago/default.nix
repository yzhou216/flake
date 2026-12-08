{ ... }:
{
  imports = [
    ../../modules/nixos/tty
    ../../modules/nixos/graphic
    ../../modules/nixos/disko/bcachefs.nix
  ];

  hardware.system76.enableAll = true;
  networking.hostName = "galago";

  /*
    Accept the AUP of the Cisco ISE portal of USFConnect, which iwd
    meets again with each new random MAC address
  */
  services.ise-aup.enable = true;

  # Release of the first install, for the defaults of stateful data
  system.stateVersion = "23.11";
}
