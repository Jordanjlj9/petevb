# patch_apk.py DEC_DIR ICON.png : turn the decoded LÖVE APK into the standalone Pete n VB app
import re, sys
from PIL import Image
dec, icon = sys.argv[1], sys.argv[2]
pkg = 'com.jordanjlj9.petevb'
m = open(dec + '/AndroidManifest.xml').read()
m = m.replace('org.love2d.android.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION', pkg + '.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION')
m = m.replace('android:authorities="org.love2d.android.androidx-startup"', 'android:authorities="%s.androidx-startup"' % pkg)
m = m.replace('android:label="LÖVE for Android"', 'android:label="Pete n VB"')
start = m.index('android:name="org.love2d.android.GameActivity"'); end = m.index('</activity>', start)
block = m[start:end]
for f in re.findall(r'<intent-filter>.*?</intent-filter>', block, re.S):
    if 'android.intent.action.MAIN' not in f and 'USB_DEVICE_ATTACHED' not in f:
        block = block.replace(f, '')
m = m[:start] + block + m[end:]
m = re.sub(r'<activity android:exported="true" android:name="org.love2d.android.DownloadActivity".*?</activity>', '', m, flags=re.S)
m = m.replace('<uses-permission android:name="android.permission.RECORD_AUDIO"/>', '')
open(dec + '/AndroidManifest.xml', 'w').write(m)
b = open(dec + '/res/values/bools.xml').read().replace('<bool name="embed">false</bool>', '<bool name="embed">true</bool>')
open(dec + '/res/values/bools.xml', 'w').write(b)
y = open(dec + '/apktool.yml').read()
y = y.replace('renameManifestPackage: null', 'renameManifestPackage: ' + pkg).replace('versionName: 11.5a', 'versionName: 1.0-petevb')
y = y.replace('doNotCompress:\n', 'doNotCompress:\n- assets/game.love\n- love\n', 1)
open(dec + '/apktool.yml', 'w').write(y)
im = Image.open(icon).convert('RGBA')
for sz, d in [(48, 'mdpi'), (72, 'hdpi'), (96, 'xhdpi'), (144, 'xxhdpi'), (192, 'xxxhdpi')]:
    im.resize((sz, sz), Image.NEAREST).save('%s/res/drawable-%s/love.png' % (dec, d))
