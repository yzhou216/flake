{
  description = "My NixOS config as a Flake";

  nixConfig = {
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://yzhou216.cachix.org"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "yzhou216.cachix.org-1:O7nGwQnLGGBGE8zYFMipVzPVN956FcV57y9SqwEP+O8="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=master";
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openwrt-imagebuilder = {
      url = "github:astro/nix-openwrt-imagebuilder";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ise-aup = {
      url = "github:yzhou216/ise-aup";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };

    scrollreversed = {
      url = "github:yzhou216/scrollreversed";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-flatpak,
      openwrt-imagebuilder,
      nix-homebrew,
      treefmt-nix,
      ise-aup,
      scrollreversed,
      ...
    }@inputs:
    let
      inherit (import ./patched.nix inputs)
        nixosSystem-patched
        disko-patched
        darwinSystem-patched
        ;

      /*
        Build the NixOS system of the machine in machines/<name>, with
        the hardware report that nixos-facter wrote for it in
        machines/<name>/facter.json.  The facter module of nixpkgs sets
        nixpkgs.hostPlatform from the report.
      */
      mkNixos =
        name:
        nixosSystem-patched {
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
            ise-aup.nixosModules.default
            {
              config.hardware.facter.reportPath =
                let
                  report = ./machines/${name}/facter.json;
                in
                if builtins.pathExists report then
                  report
                else
                  throw "machines/${name}/facter.json is missing from the flake source; run nixos-anywhere with `--generate-hardware-config nixos-facter machines/${name}/facter.json` and `git add` the report";
            }
            "${disko-patched}/module.nix"
            ./machines/${name}
          ];
        };

      /*
        Build the Darwin system of the machine in machines/<name>, with
        Homebrew and its taps managed by nix-homebrew for the primary
        user that the machine sets.
      */
      mkDarwin =
        name:
        darwinSystem-patched {
          modules = [
            { nixpkgs.hostPlatform = "aarch64-darwin"; }
            nix-homebrew.darwinModules.nix-homebrew
            ise-aup.darwinModules.default
            scrollreversed.darwinModules.default
            (
              { config, ... }:
              {
                nix-homebrew = {
                  enable = true;
                  user = config.system.primaryUser;
                  taps = {
                    "homebrew/homebrew-core" = inputs.homebrew-core;
                    "homebrew/homebrew-cask" = inputs.homebrew-cask;
                  };

                  # Enable fully-declarative tap management
                  # Taps can no longer be added imperatively with `brew tap`
                  mutableTaps = false;
                };
              }
            )
            ./machines/${name}
          ];
        };

      # Formatters of treefmt.nix, for each platform of the machines
      treefmt = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ] (system: treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix);
    in
    {
      nixosConfigurations = {
        galago = mkNixos "galago";

        /*
          When testing in a VM, `$ nixos-rebuild build-vm --flake
          .#router` does not work, since it builds the stock
          `system.build.vm`, which boots a blank root disk image and
          ignores the disko layout entirely (no bcachefs partitions,
          no swap, and no mounted subvolumes).  It also fails pure
          evaluation, because patched.nix and the package overrides of
          the modules fetch pull requests at their heads, without
          pinned hashes.  Instead, build a VM backed by a real disko
          image, which boots the actual bcachefs and swap layout:
          `$ nix build .#nixosConfigurations.router.config.system.build.vmWithDisko --impure`
        */
        router = mkNixos "router";

        # nix build .#nixosConfigurations.bcachefs-iso.config.system.build.isoImage
        bcachefs-iso = nixpkgs.lib.nixosSystem {
          modules = [
            { nixpkgs.hostPlatform = "x86_64-linux"; }
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix"
            ./machines/bcachefs-iso
          ];
        };
      };

      # nix build .#bcachefs-iso
      packages.x86_64-linux.bcachefs-iso =
        self.nixosConfigurations.bcachefs-iso.config.system.build.isoImage;

      # nix build .#openwrt
      packages.x86_64-linux.openwrt =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          profiles = openwrt-imagebuilder.lib.profiles { inherit pkgs; };

          /*
            The openwrt-imagebuilder input pins the hashes of the OpenWrt
            package indexes, which change every day or two while a
            release is maintained.  Fetch the indexes as they are now
            instead, which needs --impure.  The library passes the
            pinned hash of an index as `hash`, and that of a package or
            of the Image Builder archive as `sha256`.  The packages take
            their hashes from the indexes as fetched, and the archive of
            a release does not change, so both keep theirs.  The library
            reads the name of what fetchurl returns, so an index comes
            with its name.
          */
          fetchurl =
            args:
            if args ? hash then
              {
                inherit (args) name;
                outPath = builtins.fetchurl { inherit (args) url name; };
              }
            else
              pkgs.fetchurl args;
        in
        openwrt-imagebuilder.lib.build (
          import ./machines/fritzbox-7412 { inherit pkgs profiles; } // { inherit fetchurl; }
        );

      darwinConfigurations = {
        galapagos = mkDarwin "galapagos";
        iris = mkDarwin "iris";
        lexi = mkDarwin "lexi";
      };

      # nix fmt
      formatter = builtins.mapAttrs (_: eval: eval.config.build.wrapper) treefmt;

      /*
        `nix flake check` builds these checks, in addition to evaluating
        the NixOS configurations and the packages, which it does on its
        own.
      */
      checks = {
        # Fails on each file that `nix fmt` would change
        x86_64-linux.treefmt = treefmt.x86_64-linux.config.build.check self;

        /*
          Each nix-darwin configuration is a check too, since
          `nix flake check` ignores `darwinConfigurations`.  It builds
          them on aarch64-darwin, and evaluates them on other
          platforms with `--all-systems`.
        */
        aarch64-darwin = builtins.mapAttrs (_: host: host.system) self.darwinConfigurations;
      };
    };
}
