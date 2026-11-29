{ pkgs, ... }:
{
  documentation.dev.enable = true;

  environment.systemPackages = with pkgs; [
    # manuals
    linux-manual
  ];
}
