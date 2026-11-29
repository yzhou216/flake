{ ... }:
{
  imports = [ ../../modules/darwin ];

  system.primaryUser = "lexi";
  networking.hostName = "air";

  # State version of the first install, for the defaults of stateful data
  system.stateVersion = 7;
}
