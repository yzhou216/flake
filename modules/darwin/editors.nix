{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.emacs-macport ];

  services.emacs.package = pkgs.emacs-macport;
}
