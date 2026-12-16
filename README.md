# dotfiles 
My dotfile repo.

## Requirements

### Linux
None, just clone the repo into `~` and run the `setup.sh` script. 

The script will:
- Detect your distro (Arch/Debian/Fedora) and install dependencies
- Install Nix and the user-space packages from `.config/nixpkgs/config.nix`
- Install Oh-My-Zsh and its plugins
- Use GNU Stow to symlink dotfiles
- Clone Neovim config from https://github.com/timo-y/nvim.git
- Install GeistMono Nerd Font and Font Awesome (bar icons)

#### Installed Packages
Nix (`config.nix`): "stow" "zsh" "tmux" "git" "neovim" "nsxiv" "ripgrep" "fzf" "lazygit" "gcc" "nodejs" "eza" "i3status-rust" "xdg-desktop-portal-gnome" plus the yazi preview deps and the desktop tools (dex, wofi, brightnessctl, pamixer, redshift, fonts, …)
Distro (`setup.sh`): the packages that need hardware access or a system daemon — ghostty/alacritty, pactl/pulse, network-manager-applet, polkit-gnome, dunst, hyprlock/hypridle, i3lock/xss-lock, python-requests
Distro-specific: `fd` (Arch) or `fd-find` (Debian/Fedora)

#### Not installed by `setup.sh`
AUR / vendor apps the configs launch by name: `brave` `discord` `betterbird` `upnote` `1password` `vocalinux`. Install those by hand or the matching keybind is a no-op.

#### Usage
```bash
git clone https://github.com/timo-y/dotfiles.git ~/dotfiles
cd ~/dotfiles
chmod +x setup.sh
./setup.sh
```

After completion, restart your shell or run `source ~/.zshrc`.

#### Host overlays
Machine-specific config (monitor/display layout, keyboard layouts, audio
devices, etc.) lives in `hosts/<hostname>/` and is stowed as a **separate**
package. The base configs contain no host-specific display, keyboard or audio
settings: the window managers include `~/.config/<wm>/host.d/*.conf` (i3,
sway) and the Hyprland Lua config loads `host.d/display.lua`,
`host.d/keyboard.lua` and `host.d/audio.lua` if present. Waybar likewise runs
with `~/.config/waybar/host.jsonc` when an overlay provides one — a full config
that `include`s the shared `config.jsonc` and repeats only the keys that differ
(e.g. `modules-right` without modules for hardware the machine lacks). Missing
overlays are a no-op, so a new machine works with the base package alone. If you stow
manually, install both the base package and the overlay, and use
`--no-folding` so the overlay can merge into `~/.config`:

```bash
cd ~/dotfiles
stow -v --adopt --no-folding .
stow -v --adopt --no-folding -d hosts -t "$HOME" "$(uname -n)"
swaymsg reload
```

If `~/.config/sway` (or `i3`/`hypr`) is already a folded symlink from an older
install, remove that symlink first; otherwise stow will refuse to add
`host.d/` inside it. `setup.sh` now does this automatically.

Current overlays:
- `hosts/tptimo/`: laptop — US keyboard (German Corne), no display overrides.
- `hosts/HOME-PC/`: desktop — German keyboard, dual-monitor layout, audio
device switching and a bar layout without bluetooth/backlight.

### Devpod

On the local machine:
- [docker](https://www.docker.com/products/docker-desktop/)
- [devpod](https://devpod.sh/)

need to be installed.

Additionally the projects `.devcontainer.json` needs to contain the following part in order to add _nix_ as a feature:
```json
"features": {
         "ghcr.io/devcontainers/features/nix:1": {}
     },
```

#### Usage
In the console `cd` into your project-dir (containing the `.devcontainer`-dir or the `.devcontainer.json`) and run:
```bash
devpod up . --provider docker --dotfiles https://github.com/timo-y/dotfiles.git
```

#### Status bar modules
The Hyprland bar (Waybar) shows CPU and RAM usage where the shared config
used to show a CPU temperature reading — `cpu` and `memory` modules in
`~/.config/waybar/config.jsonc`, reflected in `hosts/*/.config/waybar/host.jsonc`.
i3/sway (i3status-rust) already show `cpu` and `memory` blocks.

`hyprland/workspaces` lists the windows of each workspace inside its button —
`format: "{name} {windows}"`, one glyph per window, mapped per app class through
`window-rewrite` (Nerd Font, so no icon theme and no SVG loader involved). That
stands in for i3's tab bar: with a window maximized (`mod+F`) the siblings it
covers stay visible. `workspace-taskbar` mode would show real app icons
instead, but on Waybar 0.16.0 + Hyprland 0.57 it renders nothing even with a
minimal config, while tray icons (same GTK image path, Papirus + librsvg
present) are fine; text glyphs are the reliable option until that is fixed.

Bar restarts go through `~/.config/waybar/launch.sh`, which starts Waybar with
`host.jsonc` when the machine ships one and with `config.jsonc` otherwise;
Hyprland's autostart calls the same script. A bare `waybar` after
`killall waybar` bypasses the overlay and brings back the modules a host
dropped (bluetooth, backlight on the desktop):

```bash
pkill waybar; setsid ~/.config/waybar/launch.sh >/dev/null 2>&1
```

`custom/window` (`.config/waybar/scripts/waybar-window.py`) replaces
`hyprland/window` for the centre title, because that module cannot report
fullscreen state. While the focused window is maximized or fullscreen the title
is upper-cased and painted orange (`#custom-window.maximized` in `style.css`),
so the state is visible without an extra badge.
