{ ... }:
{
  imports = [
    ./state-version.nix
    ../../systems/nixos/graphic.nix
    ../../disko/bcachefs-encrypted.nix
  ];

  hardware.system76.enableAll = true;
  networking.hostName = "galago";
}
