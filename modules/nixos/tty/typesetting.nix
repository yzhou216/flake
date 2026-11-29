{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # typesetting
    lilypond-unstable-with-fonts
    pandoc
  ];
}
