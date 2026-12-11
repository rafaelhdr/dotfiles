#!/bin/bash

INCLUDE_HYPRLAND=${1:-true}
OS=$(uname -s)

# Symlink the ghostty config directory as individual files (not a directory
# symlink) so we can drop a per-machine os.conf symlink alongside them that
# points at the right platform include (linux.conf / macos.conf).
link_ghostty() {
    local os_conf=$1
    local src=~/dotfiles/config/.config/ghostty

    # Replace an old whole-directory symlink from previous versions of this repo.
    [ -L ~/.config/ghostty ] && rm ~/.config/ghostty
    mkdir -p ~/.config/ghostty

    ln -sf "$src/config"     ~/.config/ghostty/config
    ln -sf "$src/linux.conf" ~/.config/ghostty/linux.conf
    ln -sf "$src/macos.conf" ~/.config/ghostty/macos.conf
    ln -sf "$src/tabs.css"   ~/.config/ghostty/tabs.css
    ln -sf "$src/$os_conf"   ~/.config/ghostty/os.conf
}

# Creating symbolic links
echo "Creating symbolic links..."
mkdir -p ~/.config
ln -sf ~/dotfiles/config/.zshrc ~/.zshrc
ln -sfn ~/dotfiles/config/.config/nvim ~/.config/nvim

# herdr keeps sockets, logs and session state next to its config, so link only
# the config file rather than the whole directory.
mkdir -p ~/.config/herdr
ln -sf ~/dotfiles/config/.config/herdr/config.toml ~/.config/herdr/config.toml

# Herdr desktop app (~/.config/herdr-app). The app writes its own files there
# (AGENTS.md, shipped layouts and mods, state), so link only what we own.
# settings.json is rewritten by the app, so the shared values are merged into
# it instead of linked. keys.json is per OS (cmd on macOS, ctrl elsewhere).
link_herdr_app() {
    local keys=$1
    local src=~/dotfiles/config/.config/herdr-app
    local dst=~/.config/herdr-app

    mkdir -p "$dst/layouts" "$dst/mods" "$dst/themes"
    ln -sf "$src/layouts/main-folders.json" "$dst/layouts/main-folders.json"
    ln -sf "$src/themes/catppuccin.json"    "$dst/themes/catppuccin.json"
    ln -sf "$src/$keys"                     "$dst/keys.json"

    # A real folder there (a copied install) is moved aside, not deleted.
    if [ -d "$dst/mods/space-folders" ] && [ ! -L "$dst/mods/space-folders" ]; then
        mv "$dst/mods/space-folders" "$dst/mods/space-folders.bak-$(date +%Y%m%d%H%M%S)"
    fi
    ln -sfn "$src/mods/space-folders" "$dst/mods/space-folders"

    python3 - "$dst/settings.json" "$src/settings.shared.json" <<'EOF'
import json, os, sys
path, shared = sys.argv[1], json.load(open(sys.argv[2]))
settings = json.load(open(path)) if os.path.exists(path) else {}
settings.update(shared)
open(path, "w").write(json.dumps(settings, indent=2) + "\n")
EOF
}

if [ "$OS" == "Darwin" ]; then
    link_ghostty macos.conf
    link_herdr_app keys.macos.json
elif [ "$INCLUDE_HYPRLAND" == "true" ]; then
    link_ghostty linux.conf

    mkdir -p ~/.local/share/nautilus-python/extensions
    ln -sf ~/dotfiles/config/.config/hypr/scripts/nautilus-set-wallpaper.py \
        ~/.local/share/nautilus-python/extensions/nautilus-set-wallpaper.py
fi

echo "Symbolic links created successfully."
