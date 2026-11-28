{ ... }:
{
  imports = [
    ./state-version.nix
    ../../systems/darwin/default.nix
  ];

  system.primaryUser = "iris";
  networking.hostName = "m1";
}
