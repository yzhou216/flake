{ pkgs, ... }:
{
  # Emacs from master, which the overlays of the tty directory provide
  services.emacs.package = pkgs.emacs-git;
}
