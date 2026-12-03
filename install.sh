#!/usr/bin/env bash

set -euo pipefail

if [[ "$EUID" -eq 0 ]]; then
    printf 'Error: do not run this script as root.\n' >&2
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    printf 'Error: pacman is required (Arch Linux).\n' >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_FILE="$REPO_DIR/pacman-packages.txt"

if [[ ! -f "$PKG_FILE" ]]; then
    printf 'Error: %s not found.\n' "$PKG_FILE" >&2
    exit 1
fi

tmp_dir=""
cleanup() {
    if [[ -n "$tmp_dir" && -d "$tmp_dir" ]]; then
        rm -rf "$tmp_dir"
    fi
}
trap cleanup EXIT

if ! command -v yay >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm git base-devel
    tmp_dir="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay.git "$tmp_dir/yay"
    (cd "$tmp_dir/yay" && makepkg -si --noconfirm)
fi

mapfile -t packages < <(grep -Ev '^\s*$' "$PKG_FILE")
if ((${#packages[@]} > 0)); then
    yay -S --needed "${packages[@]}"
fi

shopt -s dotglob nullglob
for item in "$REPO_DIR"/*; do
    name="$(basename "$item")"
    case "$name" in
        .|..|.git|README.md|pacman-packages.txt|install.sh|screenshot)
            continue
            ;;
    esac
    cp -a "$item" "$HOME/"
done
shopt -u dotglob nullglob

path_files=(
    "$HOME/.zshrc"
    "$HOME/.config/waybar/style.css"
    "$HOME/.config/scripts/wallpaper_theme.py"
    "$HOME/.config/rofi/modelo.txt"
    "$HOME/.config/rofi/config.rasi"
    "$HOME/.config/swayosd/style.css"
    "$HOME/.config/swaync/style.css"
    "$HOME/.config/waypaper/config.ini"
    "$HOME/.config/quickshell/wallpaper-selector/shell.qml"
    "$HOME/.config/hypr/hyprland/execs.lua"
    "$HOME/.config/hypr/hyprland/keybinds.lua"
    "$HOME/.config/QtProject.conf"
    "$HOME/.pki/nssdb/pkcs11.txt"
)

if [[ "$HOME" != "/home/skl4vier" ]]; then
    for file in "${path_files[@]}"; do
        if [[ -f "$file" ]]; then
            sed -i "s|/home/skl4vier|$HOME|g" "$file"
        fi
    done
fi

chmod +x "$HOME"/.config/scripts/*.sh "$HOME"/.config/scripts/*.py "$HOME"/.config/waybar/*.sh 2>/dev/null || true

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi

ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [[ ! -d "$ZSH_CUSTOM_DIR/themes/powerlevel10k" ]]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM_DIR/themes/powerlevel10k"
fi

if command -v xdg-user-dirs-update >/dev/null 2>&1; then
    xdg-user-dirs-update
fi

mkdir -p "$HOME/Imágenes/Screenshots" "$HOME/Imágenes/Wallpapers"

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f >/dev/null 2>&1 || true
fi

if [[ -f "$HOME/Imágenes/Wallpapers/Forest-Dark.png" ]] && command -v python3 >/dev/null 2>&1; then
    python3 "$HOME/.config/scripts/wallpaper_theme.py" --generate-only "$HOME/Imágenes/Wallpapers/Forest-Dark.png" >/dev/null || true
fi

if command -v systemctl >/dev/null 2>&1 && systemctl is-system-running >/dev/null 2>&1; then
    sudo systemctl enable NetworkManager bluetooth >/dev/null 2>&1 || true
fi

if [[ "$(basename "${SHELL:-}")" != "zsh" ]] && command -v zsh >/dev/null 2>&1; then
    chsh -s "$(command -v zsh)" || true
fi

printf 'Installation complete. Log out and start Hyprland.\n'
