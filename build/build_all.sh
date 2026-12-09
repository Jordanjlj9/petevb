#!/bin/bash
# build_all.sh KRISTAL_DIR OUT_DIR
# Every version of the game from this repo, into OUT_DIR:
#   Kristal-PeteVB.zip   Kristal with the mod in it (PC: run Play-PeteVB.bat, or `love .`)
#   petevb-mod.zip       just the mod folder (drop into an existing Kristal's mods folder)
#   PeteVB.love          the game as one LÖVE file (opens straight into the mod)
#   PeteVB.apk           Android
#   PeteVB.html          the web version as one file (open it in a browser)
#   PeteVB-website.zip   the web version as a site (index.html + .wasm parts)
#   site/                the same site, unzipped (for GitHub Pages)
# Needs: zip, python3, java 17+, node/npx (love.js 11.4.1 from npm), curl.
set -e
# (the APK icon step needs Pillow)
python3 -c "import PIL" 2>/dev/null || python3 -m pip install --quiet pillow || python3 -m pip install --quiet --break-system-packages pillow
K=$(cd "$1" && pwd); mkdir -p "$2"; O=$(cd "$2" && pwd)
M=$(cd "$(dirname "$0")/.." && pwd); D=$M/build
T=$(mktemp -d)
# 1. Kristal + mod, and the mod alone
mkdir -p "$T"/bundle/Kristal-PeteVB
(cd "$K" && tar --exclude=.git -cf - .) | (cd "$T"/bundle/Kristal-PeteVB && tar -xf -)
rm -rf "$T"/bundle/Kristal-PeteVB/mods/* && mkdir -p "$T"/bundle/Kristal-PeteVB/mods
cp -r "$M" "$T"/bundle/Kristal-PeteVB/mods/petevb
rm -rf "$T"/bundle/Kristal-PeteVB/mods/petevb/{.git,.github,build}
printf '@echo off\r\ncd /d "%%~dp0"\r\nset LOVE="C:\\Program Files\\LOVE\\love.exe"\r\nif not exist %%LOVE%% set LOVE=love\r\n%%LOVE%% . --mod petevb --auto-mod-start\r\n' > "$T"/bundle/Kristal-PeteVB/Play-PeteVB.bat
(cd "$T"/bundle && zip -qr -9 "$O"/Kristal-PeteVB.zip Kristal-PeteVB)
(cd "$T"/bundle/Kristal-PeteVB/mods && zip -qr -9 "$O"/petevb-mod.zip petevb)
# 2. .love and Android
bash "$D"/build_apk.sh "$K" "$T"/bundle/Kristal-PeteVB/mods/petevb "$T"/android
cp "$T"/android/game.love "$O"/PeteVB.love
cp "$T"/android/PeteVB.apk "$O"/PeteVB.apk
# 3. web (love.js)
rm -rf "$T"/web && mkdir -p "$T"/web && cp -r "$T"/android/game "$T"/web/game
cp "$D"/touchcontrols.lua "$T"/web/game/src/touchcontrols.lua
python3 "$D"/web/patch_web.py "$T"/web/game
(cd "$T"/web/game && zip -qr -9 "$T"/web/game.love .)
(cd "$T"/web && npx --yes love.js@11.4.1 -c -t "Pete n VB" -m 268435456 game.love out)
python3 "$D"/web/assemble.py "$T"/web/out "$O"/site 134217728
python3 "$D"/web/single.py "$O"/site "$O"/PeteVB.html
mkdir -p "$T"/webzip/PeteVB && cp "$O"/site/* "$T"/webzip/PeteVB/
(cd "$T"/webzip && zip -qr -9 "$O"/PeteVB-website.zip PeteVB)
rm -rf "$T"
ls -la "$O"
