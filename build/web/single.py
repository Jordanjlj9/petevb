# single.py SITE_DIR OUT.html : one self-contained HTML file of the browser version.
# The engine (love.wasm) and the game data are embedded as base64 inside the page, so it needs no
# other files and no network: double-click it (or open it in a browser) and press Play.
import base64, os, sys

site, out = sys.argv[1], sys.argv[2]
page = open(os.path.join(site, 'index.html'), encoding='utf-8').read()
wasm = open(os.path.join(site, 'love.wasm'), 'rb').read()
parts = sorted(f for f in os.listdir(site) if f.startswith('gamedata'))
parts.sort(key=lambda f: int(f[len('gamedata'):-len('.wasm')]))
data = b''.join(open(os.path.join(site, p), 'rb').read() for p in parts)


def sub(old, new):
    global page
    assert page.count(old) == 1, old
    page = page.replace(old, new, 1)


# decoder + the game data comes from the page itself instead of being downloaded
sub('var Module = {', '''// ---- single-file version: everything below the page is embedded as base64 ----
function embeddedBytes(id) {
  var s = document.getElementById(id).textContent.replace(/\\s+/g, "");
  var bin = atob(s);
  var out = new Uint8Array(bin.length);
  for (var i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}
fetchParts = function (callback, errback) {
  setStatus("Unpacking the fight…", 0.5);
  setTimeout(function () {
    try {
      var bytes = embeddedBytes("gamedata");
      setStatus("Starting the engine…", 0.9);
      callback(bytes.buffer);
    } catch (err) {
      setStatus("Couldn't unpack the game: " + err.message);
      if (errback) errback(err);
    }
  }, 30);
};

var Module = {''')
sub('  btn.disabled = true;', '''  btn.disabled = true;
  try { Module.wasmBinary = embeddedBytes("lovewasm"); } catch (err) { setStatus("Couldn't unpack the engine: " + err.message); return; }''')
sub("<b>SIZE</b><span>About 28 MB to download the first time. After that it opens from this browser's storage.</span>",
    "<b>OFFLINE</b><span>Everything is inside this one file, so it plays without internet. Keep the file to play again.</span>")

blobs = ('\n<script type="application/octet-stream" id="lovewasm">' + base64.b64encode(wasm).decode() + '</script>'
         '\n<script type="application/octet-stream" id="gamedata">' + base64.b64encode(data).decode() + '</script>\n')
page = page.rstrip() + blobs
# a full document so it opens on its own (the published page gets its skeleton from the host); the
# parser puts the title, links and styles at the top of the page into <head> by itself
page = ('<!doctype html>\n<meta charset="utf-8">\n'
        '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n' + page)
open(out, 'w', encoding='utf-8').write(page)
print('wrote', out, len(page), 'bytes; wasm', len(wasm), 'data', len(data))
