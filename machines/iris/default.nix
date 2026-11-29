{ ... }:
{
  imports = [ ../../systems/darwin/default.nix ];

  system.primaryUser = "iris";
  networking.hostName = "m1";

  # State version of the first install, for the defaults of stateful data
  system.stateVersion = 7;
}
