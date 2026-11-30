{ pkgs, ... }:
{
  nixpkgs.overlays = [
    (import (
      builtins.fetchTarball {
        url = "https://github.com/nix-community/emacs-overlay/archive/master.tar.gz";
      }
    ))

    (_: prev: {
      emacs-git = prev.emacs-git.overrideAttrs (
        _: prevAttrs: {
          src = builtins.fetchGit {
            url = "https://github.com/emacsmirror/emacs.git";
            ref = "master";
          };

          # Keep RET from being refilled away by `refill-mode' in Org
          patches = (prevAttrs.patches or [ ]) ++ [ ./emacs-refill-newline.patch ];
        }
      );
    })
  ];

  # Emacs from master, which the overlays above provide
  services.emacs.package = pkgs.emacs-git;
}
