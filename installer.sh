#!/usr/bin/env bash
# Installe Compress & Accélère sur Fedora (et autres distributions Linux)
# dans le profil utilisateur : application visible dans le menu des logiciels
# (GNOME Activities / KDE, etc.), avec son icône.
#
# Utilisation :
#   ./installer.sh              # installe (ou met à jour)
#   ./installer.sh --uninstall  # désinstalle
#
# Aucun sudo n'est nécessaire : tout est installé dans ~/.local
# (compté comme un logiciel utilisateur classique).

set -euo pipefail

APP_ID="compress-accelere"
APP_NAME="Compress & Accélère"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/CompressAccelere"
APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICONS_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/icons"

MODE="install"
if [ "${1:-}" = "--uninstall" ] || [ "${1:-}" = "-u" ]; then
    MODE="uninstall"
fi

uninstall() {
    echo "Désinstallation de $APP_NAME…"
    rm -f "$APPS_DIR/$APP_ID.desktop"
    for size in 256x256 128x128 64x64; do
        rm -f "$ICONS_ROOT/hicolor/$size/apps/$APP_ID.png"
    done
    rm -rf "$DATA_DIR"
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS_DIR" 2>/dev/null || true
    command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -qtf "$ICONS_ROOT/hicolor" 2>/dev/null || true
    echo "Terminé. L'application a été retirée du menu et du disque."
}

if [ "$MODE" = "uninstall" ]; then
    uninstall
    exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

PYTHON="${PYTHON:-python3}"

if ! command -v "$PYTHON" >/dev/null 2>&1; then
    echo "Python 3 est introuvable. Installez-le d'abord :" >&2
    echo "    sudo dnf install python3" >&2
    exit 1
fi

if ! "$PYTHON" -c "import tkinter" >/dev/null 2>&1; then
    echo "Tkinter est manquant. Installez-le d'abord :" >&2
    echo "    sudo dnf install python3-tkinter" >&2
    exit 1
fi

for required in app.py engine.py requirements.txt lancer.sh; do
    if [ ! -f "$SCRIPT_DIR/$required" ]; then
        echo "Fichier manquant : $SCRIPT_DIR/$required" >&2
        echo "Lancez ce script depuis la racine du dépôt." >&2
        exit 1
    fi
done

echo "Installation des fichiers dans $DATA_DIR…"
mkdir -p "$DATA_DIR"
cp -f "$SCRIPT_DIR/app.py" "$SCRIPT_DIR/engine.py" "$SCRIPT_DIR/requirements.txt" "$SCRIPT_DIR/lancer.sh" "$DATA_DIR/"
chmod 755 "$DATA_DIR/lancer.sh"
if [ -d "$SCRIPT_DIR/icons" ]; then
    mkdir -p "$DATA_DIR/icons"
    cp -f "$SCRIPT_DIR/icons/"*.png "$DATA_DIR/icons/"
fi

if [ -d "$SCRIPT_DIR/icons" ]; then
    echo "Installation de l'icône…"
    for pair in "256x256:compress-accelere.png" "128x128:compress-accelere-128.png" "64x64:compress-accelere-64.png"; do
        size="${pair%%:*}"
        file="${pair##*:}"
        if [ -f "$SCRIPT_DIR/icons/$file" ]; then
            mkdir -p "$ICONS_ROOT/hicolor/$size/apps"
            cp -f "$SCRIPT_DIR/icons/$file" "$ICONS_ROOT/hicolor/$size/apps/$APP_ID.png"
        fi
    done
fi

echo "Préparation de l'environnement Python (peut prendre un instant)…"
if [ ! -x "$DATA_DIR/.venv/bin/python" ]; then
    if ! "$PYTHON" -m venv "$DATA_DIR/.venv"; then
        echo "Impossible de créer l'environnement virtuel. Installez le module venv :" >&2
        echo "    sudo dnf install python3-pip" >&2
        exit 1
    fi
fi
if ! "$DATA_DIR/.venv/bin/python" -m pip install -q -r "$DATA_DIR/requirements.txt"; then
    echo "Installation des dépendances Python échouée. Vérifiez votre connexion Internet." >&2
    exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffprobe >/dev/null 2>&1; then
    echo "Note : FFmpeg / FFprobe sont absents, l'application en a besoin." >&2
    echo "    sudo dnf install ffmpeg" >&2
fi

echo "Installation dans le menu des applications…"
mkdir -p "$APPS_DIR"
cat > "$APPS_DIR/$APP_ID.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Compress & Accélère
Name[fr]=Compress & Accélère
GenericName=Compression vidéo
GenericName[fr]=Compression vidéo
Comment=Compresser et accélérer des vidéos MP4
Comment[fr]=Compresser et accélérer des vidéos MP4
Exec=$DATA_DIR/lancer.sh
TryExec=$DATA_DIR/lancer.sh
Icon=$APP_ID
Terminal=false
Categories=AudioVideo;Video;
Keywords=video;vidéo;compression;mp4;accélérer;
StartupWMClass=Compressaccelere
StartupNotify=true
EOF
chmod 644 "$APPS_DIR/$APP_ID.desktop"

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS_DIR" 2>/dev/null || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -qtf "$ICONS_ROOT/hicolor" 2>/dev/null || true
command -v desktop-file-validate >/dev/null 2>&1 && desktop-file-validate "$APPS_DIR/$APP_ID.desktop" || true

echo ""
echo "✔ $APP_NAME est installé."
echo "  - Menu des applications GNOME : tapez « Compress » dans la vue Activities."
echo "  - Ligne de commande : gtk-launch $APP_ID"
echo "  - Désinstallation : ./installer.sh --uninstall"
