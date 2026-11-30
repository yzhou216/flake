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
    desktopManager.cosmic.enable = true;
    displayManager.cosmic-greeter.enable = true;
  };

  programs = {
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

  # NetworkManager of the installer profile, which then enables iwd
  networking.networkmanager.wifi.backend = "iwd";

  /*
    Install a machine of the flake from this system with
    scripts/nixos_install.sh, which builds it on the target disk.
    disko-install, and nixos-anywhere aimed at this system, build it in
    the store of the live system, which is in RAM.
  */
  environment.systemPackages = with pkgs; [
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
