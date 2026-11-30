{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # manuals
    man-pages
    man-pages-posix
  ];
}
