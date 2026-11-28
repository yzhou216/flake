{ ... }:
{
  imports = [
    ../../modules/nixos/tty
    ../../modules/nixos/graphic
    ../../modules/nixos/disko/bcachefs-encrypted.nix
  ];

  hardware.system76.enableAll = true;
  networking.hostName = "galago";

  # Release of the first install, for the defaults of stateful data
  system.stateVersion = "23.11";
}
