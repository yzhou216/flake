/*
  This file applies open pull requests on top of flake inputs.  Each
  pull request is fetched at its current head whenever the flake is
  evaluated, which needs --impure, so that the systems follow new pushes
  to it on the next rebuild.

  TODO: remove each pull request once it is merged, and this file once
  none are left.
*/
{
  nixpkgs,
  disko,
  darwin,
  ...
}:
let
  /*
    The patched trees are imported during evaluation, so patch them with
    the packages of the evaluating system, which can always build them.
  */
  pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};

  /*
    Apply the current diff of each pull request in `pullRequests` to
    `src`, leaving out the files in `excludes`.
  */
  applyPullRequests =
    {
      name,
      src,
      pullRequests,
      excludes ? [ ],
    }:
    pkgs.applyPatches {
      inherit name src;
      patches = map (
        url:
        let
          diff = builtins.fetchurl "${url}.diff";
        in
        if excludes == [ ] then
          diff
        else
          pkgs.runCommand "${baseNameOf url}.diff" { nativeBuildInputs = [ pkgs.patchutils ]; } ''
            filterdiff -p1 ${pkgs.lib.concatMapStringsSep " " (file: "-x ${file}") excludes} ${diff} >$out
          ''
      ) pullRequests;
    };
in
rec {
  /*
    This is Nixpkgs master with the pull requests below applied.
    Evaluating a system from the patched tree imports from a derivation,
    so the patched source is built before evaluation.

    TODO: go back to `nixpkgs.lib.nixosSystem` once no pull requests are
    left.
  */
  nixpkgs-patched = applyPullRequests {
    name = "nixpkgs-patched";
    src = nixpkgs;
    pullRequests = [
      # nixos/river, kwim, kwm, nixos/kwm: init
      "https://github.com/NixOS/nixpkgs/pull/550395"
      # nixos/t3code: init
      "https://github.com/NixOS/nixpkgs/pull/566470"
      # t3code: expose the runtime packages in passthru
      "https://github.com/NixOS/nixpkgs/pull/597431"
      # nixos/makima: init
      "https://github.com/NixOS/nixpkgs/pull/595374"
    ];
  };

  /*
    Like `nixpkgs.lib.nixosSystem`, but with the modules and lib of the
    patched tree, which also becomes nixpkgs.flake.source.  The lib gets
    the overlay of lib/flake-version-info.nix that the flake of nixpkgs
    applies to its own, from the unpatched input, so that the version
    and revision of the system name the nixpkgs revision that the tree
    was patched from.  It lacks the nixos and nixosSystem attributes
    that the flake of nixpkgs adds.
  */
  nixosSystem-patched =
    args:
    import "${nixpkgs-patched}/nixos/lib/eval-config.nix" (
      {
        lib = (import "${nixpkgs-patched}/lib").extend (
          import "${nixpkgs-patched}/lib/flake-version-info.nix" nixpkgs
        );
        system = null;
        # Errors in inline modules name the file of the caller, not this one
        modulesLocation = (builtins.unsafeGetAttrPos "modules" args).file or null;
      }
      // args
      // {
        modules = args.modules ++ [ { config.nixpkgs.flake.source = nixpkgs-patched.outPath; } ];
      }
    );

  /*
    This is disko, at the commit that flake.lock pins, with the pull
    requests below applied.  The NixOS machines import the disko module
    from the patched tree, which is also built before evaluation.

    TODO: go back to `disko.nixosModules.disko` once no pull requests
    are left.
  */
  disko-patched = applyPullRequests {
    name = "disko-patched";
    src = disko;
    pullRequests = [
      # lib/types/bcachefs_filesystem: detect unlocked single-device filesystems
      "https://github.com/nix-community/disko/pull/1316"
      # lib/types/bcachefs: format devices without a label
      "https://github.com/nix-community/disko/pull/1317"
    ];
  };

  /*
    This is nix-darwin, at the commit that flake.lock pins, with the
    pull requests below applied.  The diffs leave out release.nix, which
    registers the tests of nix-darwin and changes too often for them to
    apply.

    TODO: go back to `darwin.lib.darwinSystem` once no pull requests are
    left.
  */
  darwin-patched = applyPullRequests {
    name = "darwin-patched";
    src = darwin;
    excludes = [ "release.nix" ];
    pullRequests = [
      # services/t3code: init
      "https://github.com/nix-darwin/nix-darwin/pull/1921"
    ];
  };

  /*
    Like `darwin.lib.darwinSystem`, but with the modules of the patched
    tree and the packages of the patched Nixpkgs.  The version and
    revision of the system name the nix-darwin revision that the tree was
    patched from, and those of Nixpkgs the revision that its tree was
    patched from.
  */
  darwinSystem-patched =
    args:
    import "${darwin-patched}/eval-config.nix" (
      {
        inherit (nixpkgs) lib;
      }
      // args
      // {
        modules = args.modules ++ [
          (
            { lib, ... }:
            {
              nixpkgs.source = lib.mkDefault (
                nixpkgs-patched
                // {
                  inherit (nixpkgs)
                    rev
                    shortRev
                    lastModified
                    lastModifiedDate
                    ;
                }
              );
              nixpkgs.flake.source = lib.mkDefault nixpkgs-patched.outPath;
              system.checks.verifyNixPath = lib.mkDefault false;
              system.darwinVersionSuffix = ".${darwin.shortRev or darwin.dirtyShortRev or "dirty"}";
              system.darwinRevision = lib.mkIf (darwin ? rev) darwin.rev;
            }
          )
        ];
      }
    );
}
