#!/usr/bin/env bash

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

echo -n Password:
IFS= read -rs password
echo

# Run the setup again on the next login, until it is done
setup=https://www.iloveiris.com/darwin_setup
echo "bash <(curl -fL $setup) $system" >~/.zprofile

# Install Nix
if ! command -v nix >/dev/null; then
  nix_profile=/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  if [ ! -e "$nix_profile" ]; then
    curl -fL https://nixos.org/nix/install | sh -s -- --yes
  fi
  # shellcheck source=/dev/null
  . "$nix_profile"
fi

# Clients granted Full Disk Access
tcc=/Library/Application\ Support/com.apple.TCC/TCC.db
full_disk_access="select client from access
  where auth_value and service = 'kTCCServiceSystemPolicyAllFiles'"
if ! sqlite3 "$tcc" "$full_disk_access" | grep 'com.apple.Terminal'; then
  pane=x-apple.systempreferences:com.apple.preference.security
  open "$pane?Privacy_AllFiles" || true
  echo 'Grant Full Disk Access for Terminal in System Settings' \
    'before continuing! Aborting...'
  exit 1
fi

if csrutil status | grep 'status: enabled'; then
  echo 'Disable SIP before executing! Aborting...'
  printf '\nBoot in to recovery and run\n%s\n\n' \
    "\$ csrutil enable --without fs --without debug --without nvram"
  read -rp "Press return to poweroff"
  printf '%s\n' "$password" | sudo -S shutdown -h now
  exit 1
fi

# yabai: enable non-Apple-signed arm64e binaries for Apple Silicon
printf '%s\n' "$password" | sudo -S nvram boot-args=-arm64e_preview_abi

# dotfiles
if [ ! -d ~/dotfiles ]; then
  nix-shell -p git --run \
    "git clone -b master https://gitlab.com/yiyuz/dotfiles.git ~/dotfiles"
fi
cd ~/dotfiles/
nix-shell -p gnumake stow git --run "make && make install"

# flake
if [ ! -d ~/.config/flake ]; then
  nix-shell -p git --run \
    "git clone -b master https://gitlab.com/yiyuz/flake.git ~/.config/flake"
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
printf '%s\n' "$password" | sudo -S -v
sudo "$darwin_rebuild/bin/darwin-rebuild" switch --flake ".#$system" --impure \
  --option accept-flake-config true

# Change login shell to bash for the user of the system
printf '%s\n' "$password" |
  sudo -S chsh -s /run/current-system/sw/bin/bash "$user"

# Nothing is left for the next login to run
rm -f ~/.zprofile

read -rp "Press return to reboot"
printf '%s\n' "$password" | sudo -S reboot
