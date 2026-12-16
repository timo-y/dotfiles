{
  packageOverrides = pkgs: with pkgs; {
    timosCorePackages = pkgs.buildEnv {
      name = "timos-core-tools";
      paths = [
        stow
        tmux
        oh-my-zsh
        neovim
        nodejs
        eza # ls alias
        gcc
        fd # find
        ripgrep # grep
        fzf # fuzzy finder
        git
        lazygit # git gui
        # ── yazi + preview deps ─────────────────────────────────
        yazi              # tui file manager
        poppler-utils     # pdftoppm: pdf preview
        ffmpegthumbnailer # video thumbs
        imagemagick       # broad image formats (heic, etc.)
        chafa             # terminal image preview fallback
        _7zz              # 7zz: archive preview/extract
        jq                # json preview
      ];
    };
    timosDesktopPackages = pkgs.buildEnv {
      name = "timos-desktop-tools";
      paths = [
        nsxiv
        i3status-rust
        xdg-desktop-portal-gnome
        waybar
        nerd-fonts.geist-mono
        font-awesome   # i3status-rust `icons = "awesome4"` glyphs
        # ── i3/hyprland autostart + bind dependencies ───────────
        dex            # XDG autostart spawner (all three WMs)
        wofi           # $mod+d / $mod+Shift+d launcher (hypr + sway)
        brightnessctl  # XF86MonBrightness* binds
        pamixer        # waybar pulseaudio on-click
        redshift       # i3status-rust hueshift block
        python3Packages.requests # waybar-wttr.py
        dmenu          # `dmenu_run` launcher (both i3 and hypr binds)
        feh            # wallpaper setter (i3 `feh --bg-fill`)
        flameshot      # screenshot tool ($mod+Shift+S)
        pavucontrol    # PA mixer GUI (sound block click + $mod+A)
        libnotify      # `notify-send` (audio sink switch binds)
        swaybg         # wayland wallpaper (hypr exec-once)
        thunar         # GUI file manager ($mod+E in hyprland.lua)
        # hyprlock/hypridle come from the distro packages, not nix: hypridle's
        # systemd user unit and the Hyprland >= 0.57 Lua dispatchers it calls
        # are tied to the distro build (see DESKTOP_PACKAGES_ARCH in setup.sh).
      ];
    };
  };
}
