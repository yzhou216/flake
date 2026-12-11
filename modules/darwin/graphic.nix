{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alacritty-graphics
    jankyborders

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

  fonts.packages = with pkgs; [ nerd-fonts.hack ];

  services = {
    yabai.enable = true;
    yabai.enableScriptingAddition = true;
    skhd.enable = true;
    sketchybar.enable = true;

    # Natural vertical scrolling on the trackpad alone, and three lines
    # per step of a mouse wheel, without acceleration
    scrollreversed = {
      enable = true;
      settings.lines = 3;
    };
  };
}
