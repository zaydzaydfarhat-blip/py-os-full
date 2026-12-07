#!/usr/bin/env bash
# Native Linux installer for PY-OS Full (no Termux or PRoot required).
set -Eeuo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
DATA_DIR="${HOME}/.local/share/py-os-full"
PYTHON="${PYTHON:-python3}"

if ! command -v "$PYTHON" >/dev/null 2>&1; then
    echo "Python 3 was not found. Install Python 3 with your distribution's package manager."
    exit 1
fi

if [[ ! -f /etc/os-release ]]; then
    echo "Cannot identify this Linux distribution (/etc/os-release is missing)."
    exit 1
fi
. /etc/os-release
ID_LIKE="${ID_LIKE:-}"
IDS="$ID $ID_LIKE"

if [[ $EUID -eq 0 ]]; then
    SUDO=()
elif command -v sudo >/dev/null 2>&1; then
    SUDO=(sudo)
else
    echo "This installer needs administrator permission to install system packages."
    echo "Install the Python 3 Tkinter package manually, then run this installer again."
    exit 1
fi

install_packages() {
    local manager="$1"; shift
    echo "Installing system dependencies with $manager..."
    "${SUDO[@]}" "$manager" "$@"
}

if command -v apt-get >/dev/null 2>&1 && [[ " $IDS " == *" debian "* || " $IDS " == *" ubuntu "* || " $IDS " == *" linuxmint "* || " $IDS " == *" pop "* || " $IDS " == *" zorin "* ]]; then
    "${SUDO[@]}" apt-get update
    install_packages apt-get install -y python3 python3-tk git python3-pip python3-venv
elif command -v pacman >/dev/null 2>&1; then
    install_packages pacman -Syu --needed --noconfirm python git tk
elif command -v dnf >/dev/null 2>&1; then
    install_packages dnf install -y python3 python3-tkinter git
elif command -v zypper >/dev/null 2>&1; then
    install_packages zypper --non-interactive install python3 python3-tk git
elif command -v apk >/dev/null 2>&1; then
    install_packages apk add python3 py3-tkinter git py3-pip
elif command -v xbps-install >/dev/null 2>&1; then
    install_packages xbps-install -Sy python3 python3-tkinter git
elif command -v emerge >/dev/null 2>&1; then
    install_packages emerge --ask=n dev-lang/python dev-python/python-tkinter dev-vcs/git
else
    echo "Unsupported package manager. Install Python 3, Tkinter, and Git manually."
    echo "Then rerun this script."
    exit 1
fi

if ! "$PYTHON" -c 'import tkinter' >/dev/null 2>&1; then
    echo "Tkinter is still unavailable. Install your distro's Python Tkinter package."
    exit 1
fi

mkdir -p "$BIN_DIR" "$APP_DIR" "$DATA_DIR"
cat > "$BIN_DIR/py-os" <<EOF
#!/usr/bin/env bash
PROJECT_DIR='$PROJECT_DIR'
exec "$PYTHON" "$PROJECT_DIR/cli/main.py" "$@"
EOF
cat > "$BIN_DIR/py-os-gui" <<EOF
#!/usr/bin/env bash
PROJECT_DIR='$PROJECT_DIR'
if [[ -z "${DISPLAY:-}" ]]; then
    echo "No X11 display detected. Log in to a graphical desktop with XWayland enabled, then try again."
    exit 1
fi
exec "$PYTHON" "$PROJECT_DIR/gui/pyos.py" "$@"
EOF
for name in py-os-update py-os-gui-update py-os-full-update; do
    cat > "$BIN_DIR/$name" <<EOF
#!/usr/bin/env bash
PROJECT_DIR='$PROJECT_DIR'
if [[ ! -d "$PROJECT_DIR/.git" ]]; then
    echo "Git checkout not found: $PROJECT_DIR"
    exit 1
fi
cd "$PROJECT_DIR"
git pull --ff-only
EOF
done
chmod +x "$BIN_DIR/py-os" "$BIN_DIR/py-os-gui" "$BIN_DIR/py-os-update" "$BIN_DIR/py-os-gui-update" "$BIN_DIR/py-os-full-update"

cat > "$APP_DIR/py-os.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=PY-OS
Comment=PY-OS Full desktop environment
Exec=$BIN_DIR/py-os-gui
Icon=computer
Terminal=false
Categories=Utility;System;
StartupNotify=true
EOF
chmod 644 "$APP_DIR/py-os.desktop"

# Configure the startup file for the user's actual shell (not every shell's files).
# The installer may be launched from Bash even when the user's login shell is different,
# so prefer the account's configured login shell and fall back to the current shell.
LOGIN_SHELL="${SHELL:-}"
if command -v getent >/dev/null 2>&1; then
    ACCOUNT_SHELL="$(getent passwd "${USER:-$(id -un)}" | cut -d: -f7 || true)"
    [[ -n "$ACCOUNT_SHELL" ]] && LOGIN_SHELL="$ACCOUNT_SHELL"
fi
SHELL_NAME="$(basename -- "${LOGIN_SHELL:-sh}")"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

add_path_line() {
    local file="$1" line="$2"
    mkdir -p "$(dirname -- "$file")"
    touch "$file"
    if ! grep -Fqx "$line" "$file"; then
        printf '\n# PY-OS Full command-line launchers\n%s\n' "$line" >> "$file"
    fi
    echo "Configured PATH in: $file"
}

case "$SHELL_NAME" in
    bash)
        # Bash reads .bashrc for interactive shells; login shells may use .bash_profile.
        add_path_line "$HOME/.bashrc" "$PATH_LINE"
        if [[ -f "$HOME/.bash_profile" ]]; then
            add_path_line "$HOME/.bash_profile" '[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"'
        elif [[ -f "$HOME/.profile" ]]; then
            add_path_line "$HOME/.profile" '[[ -f "$HOME/.bashrc" ]] && . "$HOME/.bashrc"'
        else
            add_path_line "$HOME/.bash_profile" '[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"'
        fi
        ;;
    zsh)
        add_path_line "$HOME/.zshenv" "$PATH_LINE"
        ;;
    fish)
        add_path_line "$HOME/.config/fish/conf.d/py-os.fish" 'fish_add_path --global "$HOME/.local/bin"'
        ;;
    *)
        # POSIX-compatible login-shell fallback (dash, sh, ksh, etc.).
        add_path_line "$HOME/.profile" "$PATH_LINE"
        echo "Shell '$SHELL_NAME' uses the POSIX .profile fallback."
        ;;
esac

echo
echo "PY-OS Full native Linux installation complete!"
echo "Run: py-os"
echo "GUI:  py-os-gui"
echo "Desktop entry: $APP_DIR/py-os.desktop"
echo
echo "For this terminal only, run:"
echo 'export PATH="$HOME/.local/bin:$PATH"'
echo "New terminals will have the commands automatically."
