{ pkgs, ... }:
{
  environment.shells = with pkgs; [ bash ];
}
