{
  imports = [ ./themes.nix ];

  # Web GUI for LLM programming agents, reachable over the network
  services.t3code = {
    enable = true;
    user = "yiyu";
    host = "0.0.0.0";
    openFirewall = true;
  };

  systemd.user.services.t3code.environment = {
    # Passphrase-less SSH key for t3code, which fetches at boot before login
    # and so must not prompt through gpg-agent while the GNOME keyring is locked
    GIT_SSH_COMMAND = "ssh -i /home/yiyu/.ssh/id_ed25519_t3code -o IdentitiesOnly=yes -o IdentityAgent=none";

    # Unattended retry mode of Claude Code, in which t3code sessions wait out a
    # usage limit until it resets instead of failing the turn
    CLAUDE_CODE_RETRY_WATCHDOG = "1";
    # Cover the 5-hour window, but keep a weekly limit from stalling for days
    CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS = toString (6 * 60 * 60 * 1000);
  };
}
