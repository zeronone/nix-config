#!/usr/bin/env bash
set -e

if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Bootstrapping nix-darwin..."
    sudo softwareupdate --install-rosetta
    sudo nix --extra-experimental-features nix-command --extra-experimental-features flakes run nix-darwin -- switch -v --flake .

    echo "####### TODO"
    echo "Give accessbility permissions for Karabiner and other apps"
elif [[ -f /etc/NIXOS ]]; then
    echo "Bootstrapping NixOS..."
    nixos-install --flake .
else
    echo "Bootstrapping home-manager..."
    nix run home-manager/master -- switch --flake ".#$(hostname)"
fi
