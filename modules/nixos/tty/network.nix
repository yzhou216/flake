{
  networking = {
    # Wi-Fi through iwd on its own, with dhcpcd for the addresses
    wireless.iwd = {
      enable = true;
      settings.General.AddressRandomization = "once";
    };

    # Use nftables as the backend instead of iptables
    nftables.enable = true;
  };

  services = {
    # OpenSSH daemon
    openssh.enable = true;

    # Options that only the tailscale module of NixOS has
    tailscale = {
      useRoutingFeatures = "both";
      extraSetFlags = [
        "--exit-node-allow-lan-access=true"
        "--operator=yiyu"
        "--ssh"
      ];
    };
  };
}
