{ pkgs, ... }:
{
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

    # NixOS
    nixos-anywhere
  ];
}
