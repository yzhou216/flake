#!/usr/bin/env bash

# Installs one of the nixosConfigurations of the flake from the live
# system of bcachefs-iso.  The live system keeps every store path that
# it adds, and its /nix/var, in tmpfs, so in RAM.  disko-install, and
# nixos-anywhere aimed at the live system itself, build the whole
# system into that store before they copy it to the disk, which runs
# out of space once the system outgrows half of the RAM.  nixos-install
# builds into the store on the target disk instead.

set -euo pipefail

usage() {
  echo 'usage: nixos_install.sh <system>' >&2
  echo 'where <system> names one of the nixosConfigurations of the flake,' \
    'such as galago' >&2
  exit 2
}

[ $# -eq 1 ] || usage
system=$1
case $system in
  '' | *[![:alnum:]_-]*) usage ;;
esac

if [ "$(id -u)" -ne 0 ]; then
  echo 'nixos_install.sh: run as root, such as with sudo' >&2
  exit 1
fi

# Flake that holds this script
flake=$(readlink -f "$(dirname "$0")/..")

# Wipe the disks of the system, then format and mount them at /mnt
disko --mode destroy,format,mount --flake "$flake#$system"

# Lix creates build directories in /nix/var/nix/b of the live system
# rather than in TMPDIR, so move them to the target disk as well.
# patched.nix and the package overrides of the modules fetch pull
# requests at their current heads, and Emacs comes from master, which
# needs --impure.
nixos-install --flake "$flake#$system" --impure \
  --option build-dir /mnt/nix/var/nix/b
