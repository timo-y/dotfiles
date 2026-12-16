#!/usr/bin/env bash
# Start Waybar with the host overlay config when this machine ships one, so a
# manual restart (`launch.sh`) picks the same layout Hyprland's autostart does.
# Without this, `killall waybar; waybar` silently falls back to the shared
# config.jsonc and the modules a host dropped (bluetooth, backlight) reappear.
#
# No `|| waybar` fallback: a broken host.jsonc should be visible in the journal
# — `journalctl --user -b -g waybar` — not traded for the wrong layout.
set -eu

bar=$(command -v waybar) || {
	echo "waybar: not installed" >&2
	exit 1
}

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/waybar"
host_config="$config_dir/host.jsonc"

if [ -f "$host_config" ]; then
	exec "$bar" -c "$host_config"
fi

exec "$bar"
