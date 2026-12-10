#!/usr/bin/env bash
set -e

PACKAGES=(
    git
    github-cli
    tree-sitter-cli
    neovim
    stow

    hyprland
    hyprpaper
    hypridle
    hyprlock
    waybar
    wl-clipboard

    kitty
    starship
    fastfetch

    zathura
    zathura-pdf-mupdf
    texlive-binextra
    texlive-fontsrecommended
    texlive-latex
    texlive-latexrecommended

    ttf-meslo-nerd
)

echo "Installing packages..."
sudo pacman -Syu --needed --noconfirm "${PACKAGES[@]}"
