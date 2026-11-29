{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    coreutils

    # NixOS
    #nixos-facter

    # typesetting
    #lilypond-unstable-with-fonts
  ];
}
