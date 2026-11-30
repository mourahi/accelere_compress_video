#!/usr/bin/env bash
# Lanceur Linux (Fedora et autres distributions) pour Compress & Accélère.
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

PYTHON="${PYTHON:-python3}"

if ! command -v "$PYTHON" >/dev/null 2>&1; then
    echo "Python 3 est introuvable. Installez-le : sudo dnf install python3" >&2
    exit 1
fi

if ! "$PYTHON" -c "import tkinter" >/dev/null 2>&1; then
    echo "Tkinter est manquant. Installez-le : sudo dnf install python3-tkinter" >&2
    exit 1
fi

if [ ! -x ".venv/bin/python" ]; then
    echo "Création de l'environnement virtuel…"
    if ! "$PYTHON" -m venv .venv; then
        echo "Impossible de créer .venv. Installez le module venv : sudo dnf install python3-pip" >&2
        exit 1
    fi
fi

echo "Vérification des dépendances…"
if ! ".venv/bin/python" -m pip install -q -r requirements.txt; then
    echo "Installation des dépendances échouée. Vérifiez votre connexion Internet." >&2
    exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1 || ! command -v ffprobe >/dev/null 2>&1; then
    echo "FFmpeg / FFprobe sont absents. Installez-les :" >&2
    echo "    sudo dnf install ffmpeg" >&2
fi

exec ".venv/bin/python" app.py "$@"
