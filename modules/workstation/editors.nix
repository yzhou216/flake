{
  pkgs,
  ...
}:
{
  services.emacs.enable = true;
  environment.systemPackages = with pkgs; [
    neovim
    steelix
    vim
  ];
}
