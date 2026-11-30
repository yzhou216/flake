{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    tectonic
    texlab
    # LaTeX previews of Org
    imagemagick
    ghostscript
  ];
}
