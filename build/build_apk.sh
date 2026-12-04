#!/bin/bash
# build_apk.sh KRISTAL_DIR MOD_DIR WORK_DIR
# Makes WORK_DIR/game (Kristal + this mod, starting straight into it, with touch controls),
# WORK_DIR/game.love and WORK_DIR/PeteVB.apk (LÖVE 11.5 for Android with the game inside).
# Signing: if KEYSTORE_B64 / KEYSTORE_PASS are set (GitHub secrets) the APK is signed with that
# key, otherwise with uber-apk-signer's debug key.
set -e
K=$(cd "$1" && pwd); M=$(cd "$2" && pwd); mkdir -p "$3"; W=$(cd "$3" && pwd); D=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$W"/dl && cd "$W"/dl
[ -f love-11.5-android.apk ] || curl -sL -o love-11.5-android.apk https://github.com/love2d/love/releases/download/11.5/love-11.5-android.apk
[ -f apktool.jar ] || curl -sL -o apktool.jar https://github.com/iBotPeaches/Apktool/releases/download/v2.9.3/apktool_2.9.3.jar
[ -f uber-apk-signer.jar ] || curl -sL -o uber-apk-signer.jar https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar
rm -rf "$W"/game && mkdir -p "$W"/game/mods
cd "$K" && cp -r main.lua conf.lua src assets data configs gamecontrollerdb.txt icon.png VERSION LICENSE "$W"/game/
cp -r "$M" "$W"/game/mods/petevb && rm -rf "$W"/game/mods/petevb/.git "$W"/game/mods/petevb/.github "$W"/game/mods/petevb/build
cp "$D"/touchcontrols.lua "$W"/game/src/touchcontrols.lua
cd "$W"/game
sed -i 's/^TARGET_MOD = nil/TARGET_MOD = "petevb"/; s/^AUTO_MOD_START = false/AUTO_MOD_START = true/; s/^RELEASE_MODE = false/RELEASE_MODE = true/' src/engine/vendcust.lua
sed -i 's/t.identity = "kristal"/t.identity = "petevb"/; s/t.window.title = "Kristal"/t.window.title = "Pete n VB"/' conf.lua
printf '\n-- on-screen touch controls (Android/iOS)\nrequire("src.touchcontrols")\n' >> main.lua
rm -f "$W"/game.love && zip -qr -9 "$W"/game.love .
cd "$W" && rm -rf dec build signed
java -jar dl/apktool.jar d -f -o dec dl/love-11.5-android.apk
python3 "$D"/patch_apk.py dec "$D"/icon.png
mkdir -p dec/assets && cp game.love dec/assets/game.love
java -jar dl/apktool.jar b dec -o build/unsigned.apk
if [ -n "$KEYSTORE_B64" ]; then
    echo "$KEYSTORE_B64" | base64 -d > "$W"/key.keystore
    java -jar dl/uber-apk-signer.jar -a build/unsigned.apk -o signed --ks "$W"/key.keystore --ksAlias "${KEYSTORE_ALIAS:-petevb}" --ksPass "$KEYSTORE_PASS" --ksKeyPass "$KEYSTORE_PASS"
    rm -f "$W"/key.keystore
else
    java -jar dl/uber-apk-signer.jar -a build/unsigned.apk -o signed
fi
cp signed/*.apk "$W"/PeteVB.apk
echo "built $W/PeteVB.apk"
