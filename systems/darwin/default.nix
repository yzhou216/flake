# Darwin preferences and config items
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.homebrew;
in
{
  imports = [
    ../nix.nix
    ../nixpkgs.nix
    ../shell.nix
    ../dev.nix
    ../vc.nix
    ../editors.nix
    ../man.nix
    ../t3code.nix
  ];

  programs.tmux.enable = true;

  environment = {
    shells = with pkgs; [ bash ];
    systemPackages = with pkgs; [
      coreutils
      emacs-macport
      alacritty-graphics
      jankyborders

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

      # NixOS
      nixos-anywhere
      #nixos-facter

      # TeX
      tectonic
      texlab
      #lilypond-unstable-with-fonts

      # graphics
      firefox
      thunderbird
      mpv
      gurk-rs
      tdf
      digital
      musescore
      swift-quit
    ];

    systemPath = [ "/opt/homebrew/bin" ];
    pathsToLink = [ "/Applications" ];
  };

  fonts.packages = with pkgs; [ nerd-fonts.hack ];

  services = {
    emacs.package = pkgs.emacs-macport;
    tailscale.enable = true;
    yabai.enable = true;
    yabai.enableScriptingAddition = true;
    skhd.enable = true;
    sketchybar.enable = true;
  };

  system = {
    startup.chime = false;

    keyboard.enableKeyMapping = true;
    keyboard.remapCapsLockToControl = true;

    defaults = {
      universalaccess = {
        reduceMotion = true;
        reduceTransparency = true;
      };

      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        AppleInterfaceStyle = "Dark"; # dark mode
        AppleInterfaceStyleSwitchesAutomatically = false;
        AppleEnableSwipeNavigateWithScrolls = false;
        _HIHideMenuBar = true;
        InitialKeyRepeat = 14;
        KeyRepeat = 1;
        "com.apple.swipescrolldirection" = false; # Disable natural scrolling
        "com.apple.trackpad.forceClick" = false;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticWindowAnimationsEnabled = false;
        NSDisableAutomaticTermination = true;
        NSDocumentSaveNewDocumentsToCloud = false;
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
        PMPrintingExpandedStateForPrint = true;
        PMPrintingExpandedStateForPrint2 = true;
        NSUseAnimatedFocusRing = false;
        NSWindowResizeTime = 0.001; # Make dialogs instantly appear
      };

      loginwindow.SHOWFULLNAME = true; # Remove name on login screen

      LaunchServices.LSQuarantine = false;

      finder = {
        _FXShowPosixPathInTitle = true;
        AppleShowAllExtensions = true;
        ShowStatusBar = true;
        ShowPathbar = false;
        CreateDesktop = false;
        FXDefaultSearchScope = "SCcf"; # Current directory
        QuitMenuItem = true;
      };

      dock = {
        autohide = true;
        autohide-time-modifier = 0.0; # Disable Dock autohide animation
        autohide-delay = 1.7976931348623157e308; # Disable Dock (kind of)
        show-recents = false;
        static-only = true; # Show running programs only
        show-process-indicators = false;
        launchanim = false;
        mineffect = "scale";
        mru-spaces = false; # Disable automatic space rearrangement
        orientation = "right";
        tilesize = 16;
        wvous-bl-corner = 1;
        wvous-br-corner = 1;
        wvous-tl-corner = 1;
        wvous-tr-corner = 1;
      };

      screencapture = {
        disable-shadow = true;
        location = "~/Pictures";
      };

      # 5 "ticks" in GUI
      ".GlobalPreferences"."com.apple.mouse.scaling" = 1.0;

      # Disable pointer acceleration
      CustomUserPreferences.NSGlobalDomain."com.apple.mouse.linear" = true;
    };
  };

  homebrew = {
    enable = true;
    global.brewfile = true;
    masApps = { };
    casks = [
      "libreoffice"
      "scroll-reverser"
      "signal"
      "steam"
    ];

    # TODO: broken! migrate taps to using nix-homebrew
    # taps = ["fujiapple852/trippy"];
    # brews = ["trippy"];
  };

  /*
    Homebrew removed --no-quarantine, so the apps of the casks keep the
    com.apple.quarantine attribute, and Gatekeeper asks before the first
    launch of each.  After the homebrew activation has run brew bundle,
    remove the attribute from the apps of the casks above.  brew info,
    run as the Homebrew user, gives the path of each app as installed,
    which follows a target that renames the app and the appdir of the
    install.  Only an app whose bundle still has the attribute is
    cleared, so that later activations leave the apps alone.  xattr acts
    on symbolic links themselves, since one that dangles would make it
    fail, and a failure is reported without stopping the activation.
  */
  system.activationScripts.postActivation.text = lib.mkIf (cfg.casks != [ ]) ''
    echo >&2 "removing the quarantine of the Homebrew casks..."
    if [ -f "${cfg.prefix}/bin/brew" ]; then
      sudo --user=${lib.escapeShellArg cfg.user} --set-home \
        "${cfg.prefix}/bin/brew" info --cask --json=v2 \
        ${lib.escapeShellArgs (map (cask: cask.name) cfg.casks)} |
        ${lib.getExe pkgs.jq} --raw-output \
          '.casks[].artifacts[] | select(has("app")) | .target // empty' |
        while IFS= read -r app; do
          if xattr -p com.apple.quarantine "$app" >/dev/null 2>&1; then
            xattr -drs com.apple.quarantine "$app" ||
              echo >&2 "warning: failed to remove the quarantine of $app"
          fi
        done ||
        echo >&2 "warning: failed to list the apps of the Homebrew casks"
    fi
  '';
}
