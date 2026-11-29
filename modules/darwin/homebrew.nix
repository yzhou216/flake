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
  environment.systemPath = [ "/opt/homebrew/bin" ];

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
