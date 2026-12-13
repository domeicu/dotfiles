#!/usr/bin/env bash
set -e

PACKAGES=(
    git
    github-cli
    tree-sitter-cli
    neovim
    stow

    hyprland
    hypridle
    hyprlock
    hyprpaper
    hyprshot
    rofi
    waybar
    wl-clipboard

    kitty
    starship
    fastfetch
    btop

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
