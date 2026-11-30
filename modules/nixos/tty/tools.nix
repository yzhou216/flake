{ pkgs, ... }:
{
  programs.htop = {
    enable = true;
    settings.show_program_path = false;
  };

  environment.systemPackages = with pkgs; [
    # network
    sshfs

    # NixOS
    nixos-facter
  ];
}
