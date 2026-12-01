{ ... }:
{
  imports = [ ../../modules/darwin ];

  system.primaryUser = "yiyu";
  networking.hostName = "galapagos";

  # State version of the first install, for the defaults of stateful data
  system.stateVersion = 7;
}
