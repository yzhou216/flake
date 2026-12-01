{ config, ... }:
{
  # Where darwin_setup.sh clones the flake
  programs.nh.flake = "/Users/${config.system.primaryUser}/.config/flake";
}
