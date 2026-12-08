{ ... }:
{
  imports = [ ../../modules/darwin ];

  system.primaryUser = "yiyu";
  networking.hostName = "galapagos";

  /*
    Accept the AUP of the Cisco ISE portal of USFConnect, which macOS
    meets again with each new private Wi-Fi address
  */
  services.ise-aup.enable = true;

  # State version of the first install, for the defaults of stateful data
  system.stateVersion = 7;
}
