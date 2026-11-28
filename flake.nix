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

    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    disko = {
      # TODO: revert to master once
      # https://github.com/nix-community/disko/pull/1277 is merged
      url = "github:nix-community/disko/6747342da148f6cb28c8405a70fe00455a0ba027";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    openwrt-imagebuilder.url = "github:astro/nix-openwrt-imagebuilder";

    darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };

    mac-app-util.url = "github:hraban/mac-app-util";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-flatpak,
      nixos-facter-modules,
      disko,
      openwrt-imagebuilder,
      nix-homebrew,
      homebrew-bundle,
      homebrew-core,
      homebrew-cask,
      mac-app-util,
      ...
    }@inputs:
    let
      inherit (import ./patched.nix inputs) nixosSystem-patched darwinSystem-patched;
    in
    {
      nixosConfigurations = {
        galago = nixosSystem-patched {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
            nixos-facter-modules.nixosModules.facter
            {
              config.facter.reportPath =
                if builtins.pathExists ./machines/nixos/facter/galago.json then
                  ./machines/nixos/facter/galago.json
                else
                  throw "Have you forgotten to run nixos-anywhere with `--generate-hardware-config nixos-facter ./facter.json`?";
            }
            disko.nixosModules.disko
            ./machines/nixos/galago.nix
          ];
        };

        /*
          When testing out in an VM, `$ nixos-rebuild build-vm --flake
          .#router` won't work, since it builds the stock
          `system.build.vm`, which boots an empty overlay root and
          ignores the disko layout entirely (no bcachefs partitions,
          no swap, and no mounted subvolumes).  It also fails pure
          evaluation, because importing
          `../../systems/nixos/commons.nix` pulls in the emacs-overlay
          `fetchTarball` without a pinned `sha256`.  Instead, build a
          VM backed by a real disko image, which boots the actual
          bcachefs/swap layout:
          `$ nix build .#nixosConfigurations.router.config.system.build.vmWithDisko --impure`
        */
        router = nixosSystem-patched {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
            nixos-facter-modules.nixosModules.facter
            {
              config.facter.reportPath =
                if builtins.pathExists ./machines/nixos/facter/router.json then
                  ./machines/nixos/facter/router.json
                else
                  throw "Have you forgotten to run nixos-anywhere with `--generate-hardware-config nixos-facter ./facter.json`?";
            }
            disko.nixosModules.disko
            ./machines/nixos/router.nix
          ];
        };

        # nix build .#nixosConfigurations.bcachefs-iso.config.system.build.isoImage
        bcachefs-iso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix"
            ./machines/nixos/bcachefs-iso.nix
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
          config = profiles.identifyProfile "avm_fritz7412" // {
            # Packages to include in the image instead of installing them later
            packages = [ "tcpdump" ];

            disabledServices = [ "dnsmasq" ];

            /*
              Files to include in the image.  UCI configuration is set
              with a uci-defaults script, as the OpenWrt Image Builder
              documentation recommends.
            */
            files = pkgs.runCommand "image-files" { } ''
              mkdir -p $out/etc/uci-defaults
              cat > $out/etc/uci-defaults/99-custom <<EOF
              uci -q batch << EOI
              set system.@system[0].hostname='testap'
              commit
              EOI
              EOF
            '';
          };
        in
        openwrt-imagebuilder.lib.build config;

      darwinConfigurations = {
        iris = darwinSystem-patched {
          system = "aarch64-darwin";
          modules = [
            mac-app-util.darwinModules.default
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                enableRosetta = true;
                user = "iris";
                taps = {
                  "homebrew/homebrew-core" = inputs.homebrew-core;
                  "homebrew/homebrew-cask" = inputs.homebrew-cask;
                  "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
                };

                # Enable fully-declarative tap management
                # Taps can no longer be added imperatively with `brew tap`
                mutableTaps = false;
              };
            }
            ./machines/darwin/iris.nix
          ];
        };

        lexi = darwinSystem-patched {
          system = "aarch64-darwin";
          modules = [
            mac-app-util.darwinModules.default
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                enableRosetta = true;
                user = "lexi";
                taps = {
                  "homebrew/homebrew-core" = inputs.homebrew-core;
                  "homebrew/homebrew-cask" = inputs.homebrew-cask;
                  "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
                };

                # Enable fully-declarative tap management
                # Taps can no longer be added imperatively with `brew tap`
                mutableTaps = false;
              };
            }
            ./machines/darwin/lexi.nix
          ];
        };
      };
    };
}
