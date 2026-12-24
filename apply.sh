#!/usr/bin/env bash
set -exo pipefail

if [[ -f STATE.env ]]; then
    source STATE.env
fi

export NIXPKGS_ALLOW_UNFREE=1

if [[ ! -z "$1" ]]; then
    echo "HOME_PROFILE=$1" > STATE.env
    source STATE.env
fi


if [[ -z "$HOME_PROFILE" ]]; then
    echo "No env specified."
    exit 1
fi

if [[ "$(uname)" == "Darwin" ]]; then
    # macOS: nix-darwin system config with the home-manager profile as a module.
    sudo NIXPKGS_ALLOW_UNFREE=1 nix --extra-experimental-features "nix-command flakes" \
        run ".#darwin-rebuild" -- switch --flake ".#$HOME_PROFILE" --impure
else
    nix run home-manager -- switch --flake ".#$HOME_PROFILE" --impure
fi
