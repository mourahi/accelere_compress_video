# Compress & Accélère

Application pour **compresser** et **accélérer** des vidéos MP4 : version **Linux Fedora**, version **Windows** et version **web** (navigateur / GitHub Pages).

## Fonctionnalités (versions bureau)

- Compression vers une **taille cible en Mo** (H.264)
- **Accélération** de la vidéo : 1×, 1,25×, 1,5×, 2×, 3×, 4×
- Édition :
  - couper le début / la fin, ou garder plusieurs extraits
  - joindre toutes les vidéos en un seul fichier
  - rotation, miroir, recadrage (16:9, 9:16, 1:1, 4:3)
  - volume, fondus, texte affiché sur la vidéo
  - luminosité / contraste / saturation
  - inverser la vidéo
  - remplacer l'audio par un MP3
  - extraire l'image affichée (JPEG / PNG)
  - supprimer le fichier d'origine après un export réussi

## Installation sur Fedora (recommandée)

L'application s'installe comme un logiciel classique : icône dans la liste des applications (vue Activities de GNOME), fenêtre regroupée dans le dock. L'installation se fait dans le profil utilisateur, **sans sudo**.

### 1. Installer les prérequis

```bash
sudo dnf install git python3 python3-tkinter python3-pip ffmpeg
```

> **FFmpeg complet** : le paquet `ffmpeg` doit fournir l'encodage H.264 (libx264) et le filtre `drawtext`. Si l'encodage H.264 échoue ou que seul `ffmpeg-free` est installé, ajoutez RPM Fusion :
>
> ```bash
> sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
> sudo dnf install ffmpeg
> ```

### 2. Récupérer le projet

```bash
git clone https://github.com/mourahi/accelere_compress_video.git
cd accelere_compress_video
```

### 3. Installer l'application

```bash
./installer.sh
```

Le script installe :

- les fichiers et l'environnement Python : `~/.local/share/CompressAccelere`
- l'icône : `~/.local/share/icons/hicolor`
- l'entrée de menu : `~/.local/share/applications/compress-accelere.desktop`

### 4. Lancer

Ouvrez la **vue Activities** (touche Super / Windows), tapez « **Compress** » et cliquez sur l'icône. Vous pouvez l'épingler au dock (clic droit → *Ajouter aux favoris*).

En ligne de commande : `gtk-launch compress-accelere`

### Mettre à jour

```bash
cd accelere_compress_video
git pull
./installer.sh
```

### Désinstaller

```bash
./installer.sh --uninstall
```

(retire le menu, l'icône et les fichiers installés)

## Essai rapide sans installation (Fedora)

Pour tester sans installer dans le menu, depuis la racine du projet :

```bash
./lancer.sh
```

Le script crée un environnement virtuel `.venv`, installe les dépendances Python puis lance l'application. FFmpeg n'est pas téléchargé sur Linux : il doit être fourni par le système (voir prérequis ci-dessus).

## Notes pour Fedora et Linux

- **Presse-papiers de fichiers** : il utilise `wl-copy` (Wayland, paquet `wl-clipboard`) ou `xclip` / `xsel` (X11). Sans ces outils, seul le chemin du fichier est copié.
- **Écran HiDPI** : l'interface se met à l'échelle automatiquement (détection du DPI). Si le résultat ne convient pas, forcez le facteur :
  ```bash
  ACV_SCALE=1.5 ./installer.sh   # ou ./lancer.sh
  ```
- **Autres distributions** : le code est identique, adaptez simplement les noms de paquets (`python3-tk`, `ffmpeg`).

## Version Windows

1. Installez [Python 3](https://www.python.org/downloads/) avec l'option **Add python.exe to PATH** (Windows 10 ou 11).
2. Double-cliquez sur `lancer.bat`.

Au premier lancement, l'application installe les dépendances Python et télécharge FFmpeg.

## Version web (GitHub Pages)

Tout se passe dans le navigateur. Aucun serveur n'est nécessaire.

1. Dans le dépôt : **Settings → Pages**.
2. Source : **Deploy from a branch**.
3. Branche : `master`, dossier : **/docs**.
4. Enregistrez. L'adresse sera :
   https://mourahi.github.io/accelere_compress_video/

Utilisation :

1. Ouvrez la page, attendez « Prêt ».
2. **Ajouter** une vidéo.
3. Indiquez la taille en Mo, la vitesse, et éventuellement **Supprimer l'audio**.
4. Optionnel : **Début ici** / **Fin ici** pour n'exporter qu'une plage (ça accélère l'encodage). **Image** enregistre l'image affichée.
5. **Lancer**. Le fichier MP4 se télécharge ensuite.
6. **Télécharger** relance le téléchargement du dernier export.

Le premier chargement télécharge FFmpeg (~25 Mo), puis le navigateur le garde en cache.

Pour tester en local avant de publier :

```bash
python -m http.server 8080 --directory docs
```

Puis ouvrez `http://localhost:8080`. Ne pas ouvrir `index.html` en double-cliquant (`file://`) : le navigateur bloquerait FFmpeg.

### Navigateurs compatibles

| Navigateur | Encodage accéléré (WebCodecs) | Secours FFmpeg Wasm |
| --- | --- | --- |
| Chrome / Edge / Opera (récents) | Oui | Oui |
| Firefox récent | Souvent oui (H.264 selon le système) | Oui |
| Safari 17+ (macOS / iOS) | Oui si H.264 est encodable | Oui |
| Internet Explorer | Non | Non |

La page doit être ouverte en **HTTPS** (GitHub Pages) ou en **localhost**. Sur téléphone, restez sur l'onglet si la mémoire est limitée.
