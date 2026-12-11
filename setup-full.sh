#!/usr/bin/env bash
set -euxo pipefail

cd /home/LightJack05/dotfiles/

sudo cp -rv ./root/* /

./setup-nix.sh
