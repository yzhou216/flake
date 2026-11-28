/*
  This file applies open pull requests on top of flake inputs.  Each
  pull request is fetched at its current head whenever the flake is
  evaluated, which needs --impure, so that the systems follow new pushes
  to it on the next rebuild.

  TODO: remove each pull request once it is merged, and this file once
  none are left.
*/
{ nixpkgs, ... }:
let
  pkgs = nixpkgs.legacyPackages.x86_64-linux;

  # Apply the current diff of each pull request in `pullRequests` to `src`
  applyPullRequests =
    {
      name,
      src,
      pullRequests,
    }:
    pkgs.applyPatches {
      inherit name src;
      patches = map (url: builtins.fetchurl "${url}.diff") pullRequests;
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
    ];
  };

  # Same as `nixpkgs.lib.nixosSystem`, but from the patched tree
  nixosSystem-patched =
    args:
    import "${nixpkgs-patched}/nixos/lib/eval-config.nix" (
      {
        lib = import "${nixpkgs-patched}/lib";
        system = null;
        # Errors in inline modules name the file of the caller, not this one
        modulesLocation = (builtins.unsafeGetAttrPos "modules" args).file or null;
      }
      // args
      // {
        modules = args.modules ++ [ { config.nixpkgs.flake.source = nixpkgs-patched.outPath; } ];
      }
    );
}
