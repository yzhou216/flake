{ pkgs, ... }:
{
  /*
    NixOS installs git-lfs through programs.git.lfs, which nix-darwin
    lacks.  `git lfs install` writes the filter to ~/.gitconfig.
  */
  environment.systemPackages = [ pkgs.git-lfs ];
}
