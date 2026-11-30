{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    tectonic
    texlab
    lilypond-unstable-with-fonts
    pandoc
    # LaTeX previews of Org
    imagemagick
    ghostscript
  ];
}
