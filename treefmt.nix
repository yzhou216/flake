/*
  Formatters and linters that `nix fmt` runs through treefmt, each on
  the files of the repository that it includes.
*/
{ lib, pkgs, ... }:
let
  # Emacs with elisp-autofmt, for treefmt-elisp.el
  emacs = pkgs.emacs-nox.pkgs.withPackages (epkgs: [ epkgs.elisp-autofmt ]);
in
{
  projectRootFile = "flake.nix";

  programs = {
    # Nix
    nixfmt.enable = true;
    deadnix.enable = true;
    statix = {
      enable = true;
      # Modules that take no arguments keep `{ ... }:` instead of `_:`
      disabled-lints = [ "empty_pattern" ];
    };

    # Shell, in the style that .editorconfig sets, which shfmt reads when
    # given no options
    shfmt.enable = true;
    shellcheck.enable = true;

    # GitHub workflows
    yamlfmt = {
      enable = true;
      # Blank lines between steps stay
      settings.formatter.retain_line_breaks = true;
    };
    actionlint.enable = true;
  };

  settings = {
    # Emacs Lisp, at a width of 72 columns
    formatter.elisp = {
      command = pkgs.writeShellApplication {
        name = "treefmt-elisp";
        text = ''
          # Emacs and elisp-autofmt write their caches to a home of their own
          HOME=$(mktemp -d)
          export HOME
          trap 'rm -rf "$HOME"' EXIT
          ${lib.getExe' emacs "emacs"} -Q --batch \
            --eval '(setq elisp-autofmt-python-bin "${lib.getExe pkgs.python3}")' \
            -l ${./treefmt-elisp.el} "$@"
        '';
      };
      includes = [ "*.el" ];
    };

    # Besides flake.lock, *.patch, and .gitignore, which treefmt-nix
    # excludes by default
    excludes = [
      ".editorconfig"
      # Hardware reports that nixos-facter writes
      "machines/nixos/facter/*.json"
      "machines/*/facter.json"
    ];
  };
}
