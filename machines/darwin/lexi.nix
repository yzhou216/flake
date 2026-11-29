{ ... }:
{
  imports = [
    ./state-version.nix
    ../../systems/darwin/default.nix
  ];

  system.primaryUser = "lexi";
  networking.hostName = "air";
}
