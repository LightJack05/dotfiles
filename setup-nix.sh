#!/usr/bin/env bash
set -euxo pipefail

mkdir -p ~/.config/nix

cat << EOF > ~/.config/nix/nix.conf
experimental-features = nix-command flakes
EOF

sudo nix-channel --add https://channels.nixos.org/nixpkgs-unstable
sudo nix-channel --update
