# PY-OS Full

PY-OS Full combines **PY-OS CLI** and **PY-OS GUI** in one project. It supports native Linux PCs as well as the original Termux environment. Both programs live in the same repository, so one update refreshes both.

## Native Linux PC installation (no Termux or PRoot)

This installs PY-OS directly into your normal Linux user account. It does not run inside PRoot and does not replace your Linux distribution or bootloader.

Supported package-manager families include:
- Debian, Ubuntu, Linux Mint, Pop!_OS and compatible distributions (APT)
- Arch Linux and Arch-based distributions (Pacman)
- Fedora (DNF)
- openSUSE (Zypper)
- Alpine Linux (APK)
- Void Linux (XBPS)
- Gentoo (Portage)

It works on CPU architectures supported by your distribution's Python 3 packages, including **x86_64** and **AArch64/ARM64**. Other architectures may work where Python and Tkinter are packaged.

Install Git, clone the project, and run the native installer:

```bash
git clone https://github.com/zaydzaydfarhat-blip/py-os-full
cd py-os-full
bash setup-linux.sh
```

The installer uses your distribution's package manager to install Python and Tkinter, then places user-level commands in `~/.local/bin` and a desktop-app entry in `~/.local/share/applications`. It may ask for your administrator password to install system packages.

Run:
- `py-os` — start the terminal interface.
- `py-os-gui` — start the PY-OS graphical desktop.
- `py-os-full-update` — update the combined project.

Make sure `~/.local/bin` is in your `PATH`. For the GUI, log in to a graphical Linux session. Tkinter needs an X11 display; Wayland desktops normally provide this through XWayland. If no display is available, the GUI launcher explains what is missing.

## Install on Termux

Use the main Termux app (not a PRoot shell):

```bash
pkg install git
git clone https://github.com/zaydzaydfarhat-blip/py-os-full
cd py-os-full
bash setup.sh
```

For the graphical desktop, install the **Termux:X11 Android app** and run `bash setup.sh` from the main Termux app. Setup installs `termux-x11-nightly`, `xorg-xdpyinfo`, Python, and Tkinter. Run `py-os-gui`: it reuses display `:0` if already running, otherwise starts Termux:X11, opens its Android activity, and launches the PY-OS desktop. **No Openbox, XFCE, or other desktop environment is required.**

## Commands

| Command | Action |
| --- | --- |
| `py-os` | Start the arrow-key terminal interface |
| `py-os-update` | Update the combined repository |
| `py-os-gui` | Start the PY-OS graphical desktop |
| `py-os-gui-update` | Update the combined repository |
| `py-os-full-update` | Update the complete PY-OS project |

All three update commands update the same combined repository, including both CLI and GUI. You can also update everything yourself with:

```bash
cd py-os-full
git pull --ff-only
```

## What's included

- `cli/` — the PY-OS terminal interface and its supporting files.
- `gui/` — the Tkinter desktop, Termux:X11 launcher, and web demo files.
- `setup.sh` — the original Termux installer.
- `setup-linux.sh` — the native Linux PC installer.

### PY-OS GUI desktop

- Desktop wallpaper, app shortcuts, clock, and Start menu.
- Welcome, Calculator, Notes, System Info, and Games apps.
- Games includes Chess (two-player with legal moves), Snake, Tic-Tac-Toe, 2048, Minesweeper, and Pong.
- The Games list scrolls when the window is too small to show every game.
- In any game, press `R` or choose **Restart** to start over; press `Q` or choose **Quit** to close that game.
- Games run locally in PY-OS windows; no browser or internet connection is needed after setup.
- App windows open centered on the screen.
- Move windows by dragging their title bars.
- Resize windows using the bottom-right corner.
- Minimize, maximize/restore, and close controls.
- Taskbar buttons let you hide and restore app windows.
- Notes are saved locally at `~/.local/share/py-os-gui/notes.json`.

The CLI and GUI are separate programs, but they are maintained and updated together in this repository.

## XFCE window test

A small test script opens multiple XFCE Terminal windows so you can check how your XFCE desktop handles separate windows:

```bash
bash tests/xfce-window-test.sh
```

You can choose the number of windows (1–12); the default is 8:

```bash
bash tests/xfce-window-test.sh 10
```

This test requires an active graphical session and `xfce4-terminal`. Close the test windows normally when finished.

For a continuous test, run:

```bash
bash tests/xfce-window-test-loop.sh
```

It opens another window every 2 seconds, but never tracks more than 12 open test windows at once. Close windows to let it continue opening replacements. Press **Ctrl+C** in the launching terminal to stop the loop; already-open test windows stay open.

## Notes

- Run `bash setup.sh` from the cloned project folder in the main Termux app.
- Run `bash setup-linux.sh` from a normal Linux user session for native PC installation.
- If you move the project folder, rerun the matching installer to refresh command paths.
- The Termux GUI launcher manages the Termux:X11 server it starts; the native Linux launcher uses the already-running desktop display.
- The optional BusyBox terminal simulator in the CLI uses BusyBox if installed.

## Credits

**Made by ChatGPT · Idea by Zayd**
