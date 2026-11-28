{ ... }:
{
  imports = [
    ./state-version.nix
    ../../systems/nixos/commons.nix
    ../../disko/bcachefs.nix
  ];

  services.dnsmasq.enable = true;
  networking.hostName = "router";
}
