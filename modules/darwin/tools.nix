{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    coreutils

    # network
    trippy # Run as root, or with --unprivileged
  ];
}
