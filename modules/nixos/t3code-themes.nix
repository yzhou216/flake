{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.t3code;
  t3 = lib.getExe' cfg.package "t3";
  defaultTheme = "modus-vivendi";

  # Modus Vivendi variants exported from the palettes of the system Emacs
  modusThemes =
    pkgs.runCommand "t3code-modus-themes" { nativeBuildInputs = [ config.services.emacs.package ]; }
      ''
        HOME="$TMPDIR" emacs -Q --batch -l ${./t3code-themes.el} "$out"
      '';

  /*
    t3code ignores symlinked theme files, so copy the themes into its
    state directory, which stays writable for themes published by hand.
    Set the environment theme only when it differs, since every `t3 theme
    set` switches all connected clients back to it.
  */
  installThemes = pkgs.writeShellScript "t3code-install-themes" ''
    set -eu
    install -D -m 0644 -t "$HOME/.t3/userdata/themes" ${modusThemes}/*.json
    if ! ${t3} theme show | grep -qxF 'Environment theme: "${defaultTheme}".'; then
      ${t3} theme set ${defaultTheme}
    fi
  '';
in
{
  config = lib.mkIf cfg.enable {
    systemd.user.services.t3code.serviceConfig.ExecStartPre = [ "${installThemes}" ];
  };
}
