{ pkgs, ... }:
{
  documentation = {
    enable = true;
    man.enable = true;
    info.enable = true;
    doc.enable = true;
  };

  environment.systemPackages = with pkgs; [
    # manuals
    man-pages
    man-pages-posix
  ];
}
