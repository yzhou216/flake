#!/usr/bin/env bash

# On a fresh Mac, run the setup straight from the flake on GitLab:
#
#   bash <(curl --fail --location \
#     https://gitlab.com/yiyuz/flake/-/raw/master/scripts/darwin_setup.sh) \
#     <system>

set -euo pipefail

usage() {
  echo 'usage: darwin_setup.sh <system>' >&2
  echo 'where <system> names one of the darwinConfigurations of the flake,' \
    'such as galapagos, iris, or lexi' >&2
  exit 2
}

[ $# -eq 1 ] || usage
# Name of the configuration, also written to ~/.zprofile
system=$1
case $system in
  '' | *[![:alnum:]_-]*) usage ;;
esac

# Run the setup again on the next login, until it is done.  The setup
# fetches this script from the master branch of the flake, the branch
# that it clones below, so that every login runs the same version.
setup=https://gitlab.com/yiyuz/flake/-/raw/master/scripts/darwin_setup.sh
echo "bash <(curl --fail --location $setup) $system" >~/.zprofile

# Show a message in the terminal and in a dialog
notify() {
  printf '\n%s\n\n' "$1"
  osascript -e 'on run argv' \
    -e 'display dialog (item 1 of argv) with title "darwin_setup" ¬
      buttons {"OK"} default button 1' \
    -e 'end run' "$1" >/dev/null || true
}

# Whether Terminal has Full Disk Access.  The database of TCC is itself
# protected by it, so the query fails until Terminal has it.
full_disk_access() {
  sqlite3 '/Library/Application Support/com.apple.TCC/TCC.db' \
    "select client from access
      where auth_value and service = 'kTCCServiceSystemPolicyAllFiles'" \
    2>/dev/null | grep --fixed-strings com.apple.Terminal >/dev/null
}

# Requirements, checked before the setup changes anything, so that it
# can start over once they are met
if ! full_disk_access; then
  notify "Terminal needs Full Disk Access.  Turn it on for Terminal in the \
System Settings that open next, and choose Quit & Reopen when asked.  The \
setup continues when Terminal reopens."
  pane=x-apple.systempreferences:com.apple.preference.security
  open "$pane?Privacy_AllFiles" || true
  exit 1
fi

if csrutil status | grep 'status: enabled' >/dev/null; then
  notify "System Integrity Protection is enabled.  After the Mac shuts down, \
boot into recovery, open Terminal from the Utilities menu, and run

csrutil enable --without fs --without debug --without nvram

Then restart and open Terminal.  The setup continues there."
  read -rp 'Press return to shut down'
  osascript -e 'tell application "System Events" to shut down' ||
    echo 'Shut down from the Apple menu' >&2
  exit 1
fi

# Password, asked once by sudo.  sudo caches it for this terminal, and
# the loop in the background keeps the cache from expiring until the
# setup exits, so that neither the commands below nor the Nix installer,
# which runs sudo itself, ask for it again.
sudo --validate
while kill -0 $$ 2>/dev/null &&
  sudo --non-interactive --validate 2>/dev/null; do
  sleep 60
done &
keepalive=$!
trap 'kill "$keepalive" 2>/dev/null || true' EXIT

# Install Nix
if ! command -v nix >/dev/null; then
  nix_profile=/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  if [ ! -e "$nix_profile" ]; then
    curl --fail --location https://nixos.org/nix/install | sh -s -- --yes
  fi
  # shellcheck source=/dev/null
  . "$nix_profile"
fi

# yabai: enable non-Apple-signed arm64e binaries for Apple Silicon
sudo nvram boot-args=-arm64e_preview_abi

# dotfiles
if [ ! -d ~/dotfiles ]; then
  nix-shell --packages git --run "git clone --branch master \
    https://gitlab.com/yiyuz/dotfiles.git ~/dotfiles"
fi
cd ~/dotfiles/
nix-shell --packages gnumake stow git --run "make && make install"

# flake
if [ ! -d ~/.config/flake ]; then
  nix-shell --packages git --run "git clone --branch master \
    https://gitlab.com/yiyuz/flake.git ~/.config/flake"
fi
cd ~/.config/flake/

# nix with flakes, which a fresh install of Nix does not enable, and
# with the settings of the flake, which the configurations accept
nix_flakes() {
  nix --extra-experimental-features 'nix-command flakes' \
    --accept-flake-config "$@"
}

systems=$(nix_flakes eval --raw .#darwinConfigurations \
  --apply 'configurations: toString (builtins.attrNames configurations)')
case " $systems " in
  *" $system "*) ;;
  *)
    echo "The flake has no darwinConfigurations.$system, only: $systems" >&2
    exit 1
    ;;
esac

# The user that the configuration sets up, whose login shell becomes bash.
# patched.nix fetches pull requests at their current heads, which needs
# --impure, as in nixos_install.sh.
user=$(nix_flakes eval --impure --raw \
  ".#darwinConfigurations.$system.config.system.primaryUser")

# nix-darwin, with the darwin-rebuild of the darwin input that flake.lock pins
darwin_rebuild=$(nix_flakes build --impure --no-link --print-out-paths \
  ".#darwinConfigurations.$system.config.system.build.darwin-rebuild")
sudo "$darwin_rebuild/bin/darwin-rebuild" switch --flake ".#$system" --impure \
  --option accept-flake-config true

# Change login shell to bash for the user of the system
sudo chsh -s /run/current-system/sw/bin/bash "$user"

# Nothing is left for the next login to run
rm -f ~/.zprofile

read -rp "Press return to reboot"
sudo reboot
