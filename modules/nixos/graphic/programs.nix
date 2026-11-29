{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    tdf
    digital
    musescore
    libreoffice
    prismlauncher
    lutris
    anki

    nyxt
    tor-browser
    mpv
    signal-desktop
    gurk-rs

    # Android
    android-tools
    scrcpy
  ];

  programs = {
    firefox = {
      enable = true;
      package = pkgs.librewolf;
      nativeMessagingHosts.packages = [ pkgs.ff2mpv-rust ];
    };

    thunderbird.enable = true;
    obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [ wlrobs ];
    };
    ente-auth.enable = true;
    kdeconnect.enable = true;
    steam.enable = true;
  };

  services.flatpak = {
    enable = true;
    update.onActivation = true;
    uninstallUnmanaged = true;
    packages = [ ];
  };
}
