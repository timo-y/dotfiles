#!/usr/bin/env python3
"""Waybar custom module: focused window title, orange + CAPS while the window
is maximized or fullscreen.

`hyprland/window` only prints the title and exposes no fullscreen state, so the
state has to come from `hyprctl activewindow`. Prints `class` so style.css can
colour the maximized/fullscreen case:

    #custom-window.maximized { color: #fab387; }

mod+F binds `fullscreen --mode maximized` (state 1); real fullscreen is 2, both
at once is 3. State 0 prints the title untouched.
"""

import json
import subprocess
import sys


def hyprctl(*args):
    out = subprocess.run(
        ["hyprctl", *args, "-j"], capture_output=True, text=True, check=True
    ).stdout
    return json.loads(out)


def emit(text, css_class=None, tooltip=""):
    payload = {"text": text, "tooltip": tooltip}
    if css_class:
        payload["class"] = css_class
    print(json.dumps(payload))


def main():
    active = hyprctl("activewindow")
    title = (active or {}).get("title", "")
    if not active or not title:
        emit("")
        return

    state = active.get("fullscreen", 0)
    # Older Hyprland reported a bool here; newer builds report 0/1/2/3.
    if isinstance(state, bool):
        state = 2 if state else 0

    if not state:
        emit(title, tooltip=title)
        return

    full = state in (2, 3)
    emit(
        title.upper(),
        "fullscreen" if full else "maximized",
        f"{'Fullscreen' if full else 'Maximized'}: {title}",
    )


if __name__ == "__main__":
    try:
        main()
    except Exception as err:  # keep the module alive instead of blanking the bar
        emit("", tooltip=f"waybar-window: {err}")
        print(f"waybar-window: {err}", file=sys.stderr)
