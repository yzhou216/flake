{ config, ... }:
{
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
        # Where kwm saves its screenshots too
        location = "~/Pictures/Screenshots";
      };

      # 5 "ticks" in GUI
      ".GlobalPreferences"."com.apple.mouse.scaling" = 1.0;

      # Disable pointer acceleration
      CustomUserPreferences.NSGlobalDomain."com.apple.mouse.linear" = true;

      /*
        Switch to desktop 1 to 6 (symbolic hot keys 118 to 123) with cmd+1
        to cmd+6, and move to the desktop on the left or right (79 and 81)
        with cmd+semicolon and cmd+quote, as the tags of kwm, since yabai
        cannot focus spaces on macOS 27.  Save a picture of a selected area
        as a file (30) with cmd+alt+s, and copy one to the clipboard (31)
        with cmd+ctrl+alt+s, for the super+alt+s of kwm, since macOS asks
        before it lets skhd capture the screen.  A shortcut is given as the
        character, the virtual key code, and the sum of the masks of its
        modifiers.
      */
      CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys =
        let
          # Modifier masks of cmd, alt and ctrl
          command = 1048576;
          option = 524288;
          control = 262144;
          shortcut = modifiers: character: keyCode: {
            enabled = true;
            value = {
              parameters = [
                character
                keyCode
                modifiers
              ];
              type = "standard";
            };
          };
          cmd = shortcut command;
        in
        builtins.listToAttrs (
          builtins.genList (i: {
            name = toString (118 + i);
            value = cmd (49 + i) (builtins.elemAt [ 18 19 20 21 23 22 ] i);
          }) 6
        )
        // {
          "30" = shortcut (command + option) 115 1;
          "31" = shortcut (command + control + option) 115 1;
          "79" = cmd 59 41;
          "81" = cmd 39 39;
        };
    };

    # Make the directory of screenshots, without which macOS saves them to the
    # desktop, and apply the keyboard shortcuts at once, which macOS otherwise
    # reads at the next login
    activationScripts.postActivation.text = ''
      sudo --user=${config.system.primaryUser} -- \
        mkdir -p ~${config.system.primaryUser}/Pictures/Screenshots
      launchctl asuser "$(id -u -- ${config.system.primaryUser})" \
        sudo --user=${config.system.primaryUser} -- \
        /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };
}
