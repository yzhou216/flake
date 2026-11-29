{ pkgs, ... }:
{
  programs.htop = {
    enable = true;
    settings.show_program_path = false;
  };

  environment.systemPackages = with pkgs; [
    # NixOS
    nixos-facter
  ];
}
