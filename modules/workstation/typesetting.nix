{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    tectonic
    texlab
  ];
}
