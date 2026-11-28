{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ../nix.nix
    ../nixpkgs.nix
    ../shell.nix
    ../dev.nix
    ../vc.nix
    ../editors.nix
    ../man.nix
    ./t3code-themes.nix
  ];

  # Bootloader
  boot = {
    kernelPackages = pkgs.linuxPackages_testing;

    # Build the out-of-tree bcachefs module on 7.4, which made struct
    # mnt_idmap const throughout the VFS, with the 7.3.6 workqueue fix from
    # nixpkgs b1553ce39d66 until the pinned nixpkgs carries it
    # TODO: remove once linuxPackages.bcachefs builds on 7.4 in nixpkgs
    bcachefs.modulePackage =
      (config.boot.kernelPackages.callPackage pkgs.bcachefs-tools.kernelModule { }).overrideAttrs
        (prevAttrs: {
          patches =
            prevAttrs.patches or [ ]
            ++ lib.optional (
              config.boot.kernelPackages.kernel.kernelAtLeast "7.3.6"
              && !lib.any (p: lib.hasSuffix "/compat-7.3.6.patch" (toString p)) (prevAttrs.patches or [ ])
            ) ./bcachefs-compat-7.3.6.patch
            ++ [ ./bcachefs-linux-7.4.patch ];
        });

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  zramSwap.enable = true;

  networking = {
    # Use iwd as the IEEE 802.11 backend for NetworkManager
    networkmanager.wifi.backend = "iwd";
    wireless.iwd = {
      enable = true;
      settings = {
        General.AddressRandomization = "once";
        IPv6.Enabled = true;
        Settings.AutoConnect = true;
      };
    };

    # Use nftables as the backend instead of iptables
    nftables.enable = true;
    firewall = {
      enable = true;
      package = pkgs.nftables;
      # Open ports in the firewall
      #allowedTCPPorts = [ ... ];
      #allowedUDPPorts = [ ... ];
    };

    # Network proxy
    #proxy.default = "http://user:password@proxy:port/";
    #proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  };

  # Internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS"
      "LC_IDENTIFICATION"
      "LC_MEASUREMENT"
      "LC_MONETARY"
      "LC_NAME"
      "LC_NUMERIC"
      "LC_PAPER"
      "LC_TELEPHONE"
      "LC_TIME"
    ] (locale: "en_US.UTF-8");
  };

  #i18n.inputMethod = {
  #  enabled = "ibus";
  #  ibus.engines = [ pkgs.ibus-handwrite-chinese ];
  #};

  #services.udev.packages = [ pkgs.ibus-handwrite-chinese ];

  nixpkgs.overlays = [
    (import (
      builtins.fetchTarball {
        url = "https://github.com/nix-community/emacs-overlay/archive/master.tar.gz";
      }
    ))

    (final: prev: {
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

      emacs-unstable = prev.emacs-unstable.overrideAttrs (
        _: _: {
          src = final.emacs-git.src;
        }
      );
    })
  ];

  virtualisation.podman = {
    enable = true;
    dockerSocket.enable = true;
  };

  services = {
    snapper.configs.home = {
      SUBVOLUME = "/home/yiyu";
      FSTYPE = "bcachefs";
      ALLOW_USERS = [ "yiyu" ];
      TIMELINE_CREATE = true;
      TIMELINE_CLEANUP = true;

      # Keep one day of hourly and three days of daily snapshots
      TIMELINE_LIMIT_HOURLY = 24;
      TIMELINE_LIMIT_DAILY = 3;
      TIMELINE_LIMIT_MONTHLY = 0;
      TIMELINE_LIMIT_YEARLY = 0;
    };

    automatic-timezoned.enable = true;

    pipewire.alsa = {
      enable = true;
      support32Bit = true;
    };

    # Common UNIX Printing System
    printing.enable = true;

    # OpenSSH daemon
    openssh.enable = true;

    # Touchpad support (enabled default in most desktopManager)
    libinput.enable = true;

    guix = {
      enable = true;
      gc.enable = true;
    };

    tailscale = {
      enable = true;
      useRoutingFeatures = "both";
      extraSetFlags = [
        "--exit-node-allow-lan-access=true"
        "--operator=yiyu"
        "--ssh"
      ];
    };

    # Web GUI for LLM programming agents, reachable over the network
    t3code = {
      enable = true;
      user = "yiyu";
      host = "0.0.0.0";
      openFirewall = true;
    };

    # BitTorrent daemon with an HTTP API and web UI on localhost:3030
    #rqbit = {
    #  enable = true;
    #  user = "yiyu";
    #  group = "users";
    #  downloadDir = "/home/yiyu/Downloads";
    #};

    keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main.capslock = "leftcontrol";
          "control"."[" = "esc";
        };
      };
    };
  };

  # Download directory of rqbit, which must exist before it starts
  systemd.tmpfiles.settings."10-rqbit"."/home/yiyu/Downloads".d = {
    user = "yiyu";
    group = "users";
    mode = "0755";
  };

  # Passphrase-less SSH key for t3code, which fetches at boot before login and
  # so must not prompt through gpg-agent while the GNOME keyring is locked
  systemd.services.t3code.environment.GIT_SSH_COMMAND =
    "ssh -i /home/yiyu/.ssh/id_ed25519_t3code -o IdentitiesOnly=yes -o IdentityAgent=none";

  # Unattended retry mode of Claude Code, in which t3code sessions wait out a
  # usage limit until it resets instead of failing the turn
  systemd.services.t3code.environment = {
    CLAUDE_CODE_RETRY_WATCHDOG = "1";
    # Cover the 5-hour window, but keep a weekly limit from stalling for days
    CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS = toString (6 * 60 * 60 * 1000);
  };

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    acpilight.enable = true;
  };

  security = {
    # Use sudo-rs and doas instead of sudo
    sudo.enable = false;
    sudo-rs = {
      enable = true;
      extraConfig = ''
        Defaults !pwfeedback
      '';
    };

    doas = {
      enable = true;
      extraRules = [
        {
          groups = [ "wheel" ];
          keepEnv = true;
          persist = true;
        }
      ];
    };

    rtkit.enable = true;
  };

  # User account
  users.users.yiyu = {
    isNormalUser = true;
    description = "Yiyu Zhou";
    extraGroups = [
      "input"
      "wheel"
      "video"
      "networkmanager"
      "podman"
    ];

    # mkpasswd -m sha-512 <the_most_secure_password>
    hashedPassword = "$6$yM8t/1VCAl66Y7XD$dmvt7Xq6iGLU3uJ9lcpUvr/7PZxt7IzYsoZbm4s42pejndU4IAMW4YbP4JcQK5KxI5DzSwLjPFCYY/OETznnO1";
  };

  environment.systemPackages = with pkgs; [
    readline
    tree
    zstd
    skim
    ffmpeg

    # network
    wget
    sshfs
    dumbpipe
    miniserve

    # spell checker
    aspell
    aspellDicts.en

    # manuals
    linux-manual

    # NixOS
    nixos-anywhere
    nixos-facter

    # typesetting
    #tectonic
    texlab
    lilypond-unstable-with-fonts
    pandoc
  ];

  programs = {
    # GNU Privacy Guard
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    git = {
      enable = true;
      lfs.enable = true;
    };

    neovim.enable = true;
    tmux.enable = true;

    htop = {
      enable = true;
      settings.show_program_path = false;
    };

    nh = {
      enable = true;
      flake = "/home/yiyu/.config/flake";
      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };
    };

    nix-index.enable = true;

    /*
      Some programs need SUID wrappers, can be configured further or
      are started in user sessions.
    */
    #mtr.enable = true;
  };
}
