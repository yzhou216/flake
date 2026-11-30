{ ... }:
{
  imports = [
    ../../modules/nixos/tty
    ../../modules/nixos/disko/bcachefs.nix
  ];

  services.dnsmasq.enable = true;
  networking.hostName = "router";

  # Release of the first install, for the defaults of stateful data
  system.stateVersion = "23.11";
}
