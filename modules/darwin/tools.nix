{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    coreutils

    # typesetting
    #lilypond-unstable-with-fonts
  ];
}
