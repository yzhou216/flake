{ pkgs, ... }:
{
  environment = {
    systemPackages = with pkgs; [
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

    pathsToLink = [ "/Applications" ];
  };

  fonts.packages = with pkgs; [ nerd-fonts.hack ];

  services = {
    yabai.enable = true;
    yabai.enableScriptingAddition = true;
    skhd.enable = true;
    sketchybar.enable = true;
  };
}
