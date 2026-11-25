# Skl4vier's chill-dots!

## Preview

<p align="center">
  <img src="screenshot/20261125_112912.png" alt="chill image" width="900">
</p>

<p align="center">
  <img src="screenshot/20261125_112947.png" alt="another chill image" width="900">
</p>

<p align="center">
  <img src="screenshot/20261125_113013.png" alt="another chill image" width="900">
</p>

<p align="center">
  <img src="screenshot/20261125_113721.png" alt="another chill image" width="900">
</p>


## Cloning the Repository
To get started, clone the repository to your local machine:
```bash
git clone https://github.com/sklavier/dotfiles.git
cd dotfiles
```

## Installation
Run the installation script as your regular user (do **not** run it with `sudo`):
```bash
chmod +x install.sh
./install.sh
```

The script will automatically:
1. Install `yay` if it is not already installed.
2. Install all required official and AUR packages listed in `pacman-packages.txt`.
3. Copy the dotfiles, wallpapers, fonts, and themes into your `$HOME`.
4. Replace hardcoded `/home/skl4vier/` paths with your `$HOME` directory.
5. Install **Oh My Zsh** (`~/.oh-my-zsh`) and **Powerlevel10k** (`powerlevel10k/powerlevel10k`).
6. Initialize XDG user directories (`xdg-user-dirs-update`), refresh fonts, and generate the initial wallpaper theme.
7. Set `zsh` as your default shell.

## Important!

> [!CAUTION]
> **Hardcoded file paths (`/home/skl4vier/`)**
> Several configuration files (`.zshrc`, `.config/rofi/config.rasi`, `.config/rofi/modelo.txt`, `.config/waybar/style.css`, `.config/waypaper/config.ini`, `.config/swaync/style.css`, `.config/swayosd/style.css`, `.config/scripts/wallpaper_theme.py`, `.config/quickshell/wallpaper-selector/shell.qml`, `.config/hypr/hyprland/execs.lua`, `.config/hypr/hyprland/keybinds.lua`, `.config/QtProject.conf`, `.pki/nssdb/pkcs11.txt`) contain hardcoded paths pointing to `/home/skl4vier/`.
> `./install.sh` replaces them with your `$HOME` automatically, **but if you copy files manually**, make sure to replace `skl4vier` with your own username or those programs will fail to launch/apply themes.

> [!IMPORTANT]
> **Oh My Zsh & Powerlevel10k are not bundled**
> `.zshrc` loads **Oh My Zsh** from `~/.oh-my-zsh` with the `powerlevel10k/powerlevel10k` theme, which are not included in this repository. `./install.sh` clones both automatically; if you install manually, you must install them beforehand.

> [!NOTE]
> **`yay` and Hyprland plugins**
> - `pacman-packages.txt` includes AUR packages (such as `waybar-cava`, `waypaper`, `python-pywal`, `python-pywalfox`), and `~/.config/scripts/update.sh` relies on `yay`. If installing manually on a fresh Arch Linux setup, make sure you have [yay](https://github.com/Jguer/yay) installed first.
> - Once inside Hyprland, run `update` (or `~/.config/scripts/update.sh`) to register and build the `dynamic-cursors` plugin with `hyprpm`.
