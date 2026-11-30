{
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/nix.nix
    ../../modules/nixos/bcachefs
  ];

  boot.supportedFilesystems.bcachefs = true;
  isoImage.squashfsCompression = "zstd";
  zramSwap.enable = true;

  services = {
    openssh.enable = true;
    desktopManager.cosmic.enable = true;
    displayManager.cosmic-greeter.enable = true;
  };

  programs = {
    git.enable = true;
    neovim.enable = true;
    tmux.enable = true;

    htop = {
      enable = true;
      settings.show_program_path = false;
    };

    firefox = {
      enable = true;
      package = pkgs.librewolf;
    };
  };

  networking = {
    networkmanager.wifi.backend = "iwd";
    wireless.iwd = {
      enable = true;
      settings = {
        IPv6.Enabled = true;
        Settings.AutoConnect = true;
      };
    };
  };

  /*
    Install a machine of the flake from this system with
    scripts/nixos_install.sh, which builds it on the target disk.
    disko-install, and nixos-anywhere aimed at this system, build it in
    the store of the live system, which is in RAM.
  */
  environment.systemPackages = with pkgs; [
    bcachefs-tools
    disko
    dumbpipe
    nixos-anywhere
    nixos-facter
    sendme
    skim
    tree
    wget
    zstd
  ];
}
