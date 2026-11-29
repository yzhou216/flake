{ pkgs, ... }:
{
  # Graphics stack of nixos-facter-modules, which tty turns off
  facter.detected.graphics.enable = true;

  environment.systemPackages = with pkgs; [
    # Theming
    adwaita-icon-theme
    gnome-themes-extra
    libsForQt5.qt5ct
    qt6Packages.qt6ct
  ];

  programs.kwm = {
    enable = true;
    withUWSM = true;
    extraPackages = with pkgs; [
      alacritty-graphics
      kwim
      pamixer
      kanshi
      yambar
      wmenu
      fnott
      wayshot
      slurp
      wl-clipboard-rs
      swayidle
      wayland-pipewire-idle-inhibit
      wl-kbptr
    ];
  };

  xdg.portal.wlr.settings.screencast.chooser_type = "none";

  services.wlock.enable = true;

  # Authentication agent for polkit prompts such as Signal Desktop backups
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };
}
