# Hyprland rice dotfiles

This folder collects the rice changes from the earlier chats in one installable dotfiles tree.

## Included settings

- Hyprland Lua startup for awww-daemon, the Flameshot tray daemon, and Quickshell; current gaps are 4 inner / 6 outer; sharp corners and transparent active/inactive border colors.
- Workspace switching (Super+number) uses 600ms slide transitions with easeOutQuint easing.
- Tiled window movement and resize use the slide animation, and the focus-change fade is disabled. Super+Shift+D sets the focused window to floating, sizes it to 40% of the active monitor in each dimension, and centers it.
- Quickshell Sway-style compact top bar, live workspaces, existing status scripts, system tray, battery percentage, and “Charging” only while charging.
- Rofi wallpaper picker centered at 50% width and height, 3×3 grid, 15em previews, random transitions.
- Rofi clipboard history menu on Super+Shift+V, using cliphist for text and image entries and the same Rofi theme as drun.
- awww transition rate set to 60 FPS (awww defaults to 30 FPS). Keep this at or above the monitor refresh rate for smoother animation.
- Kitty background opacity 0.85.
- Fish greeting override: Fastfetch is suppressed only inside Kitty.
- Fastfetch uses the included raven.txt and shows only RAM, CPU, GPU, Storage, Shell, and OS.
- The three Polybar scripts used by the Quickshell status bar.

## Install

1. Put this folder at /home/dots. The installer can also run from another directory, since it finds its own location.
2. Run:

~~~bash
cd /home/dots
./install.sh install
~~~

3. Verify symlinks:

~~~bash
./install.sh status
~~~

The installer backs up any existing files under .backups/YYYYMMDD-HHMMSS before linking the dotfiles. Re-running install is safe; already-correct links are left alone. It does not install packages or change your wallpaper directory.

To initialize local Git history:

~~~bash
cd /home/dots
git init
git add .
git commit -m "Add Hyprland rice dotfiles"
~~~

To undo the installed links and restore the latest backup:

~~~bash
./install.sh restore
~~~

Changed files found during restore are preserved under .backups/restore-rescue-*/.

## Dependencies and notes

Install the packages separately: Hyprland, Quickshell, awww, Rofi, cliphist, wl-clipboard, Fastfetch, Kitty, and Fish. On Arch, install the clipboard tools with `sudo pacman -S cliphist wl-clipboard`. The wallpaper selector expects wallpapers in `$XDG_PICTURES_DIR/Wallpapers` or `~/Pictures/Wallpapers`. Bar status scripts may also need xinput, curl, jq, checkupdates, and paru.

Fastfetch reads the art from `~/.config/fastfetch/raven.txt`. The battery module reads `/sys/class/power_supply` and refreshes every 30 seconds.
