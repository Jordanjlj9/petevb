# assemble.py LOVEJS_OUT SITE_DIR [MEMORY] : turn love.js output into the published page + files
# (scripts inlined into one page; the game data split into parts under the 15 MB file limit)
import json, os, sys
src, site = sys.argv[1], sys.argv[2]
memory = int(sys.argv[3]) if len(sys.argv) > 3 else 268435456
here = os.path.dirname(os.path.abspath(__file__))
os.makedirs(site, exist_ok=True)
for f in os.listdir(site):
    os.remove(os.path.join(site, f))

data = open(os.path.join(src, 'game.data'), 'rb').read()
PART = 12 * 1024 * 1024
parts = []
for i in range(0, len(data), PART):
    # raw bytes; named .wasm only because that's a binary type the host serves as-is
    name = 'gamedata%d.wasm' % (len(parts) + 1)
    open(os.path.join(site, name), 'wb').write(data[i:i + PART])
    parts.append(name)

g = open(os.path.join(src, 'game.js')).read()
g = g.replace("var Module;\n", "", 1)
g = g.replace("if (typeof Module === 'undefined') Module = eval('(function() { try { return Module || {} } catch(e) { return {} } })()');", "", 1)
hook = "function fetchRemotePackage(packageName, packageSize, callback, errback) {\n      if (Module.fetchParts) { Module.fetchParts(callback, errback); return; }"
assert "function fetchRemotePackage(packageName, packageSize, callback, errback) {" in g
g = g.replace("function fetchRemotePackage(packageName, packageSize, callback, errback) {", hook, 1)
assert 'eval(' not in g

l = open(os.path.join(src, 'love.js')).read()
assert '</script' not in l and '</script' not in g

page = open(os.path.join(here, 'page.html')).read()
page = (page.replace('__DATA_PARTS__', json.dumps(parts))
            .replace('__DATA_SIZE__', str(len(data)))
            .replace('__MEMORY__', str(memory))
            .replace('__GAME_JS__', g)
            .replace('__LOVE_JS__', l))
open(os.path.join(site, 'index.html'), 'w').write(page)
os.link(os.path.join(src, 'love.wasm'), os.path.join(site, 'love.wasm')) if False else open(os.path.join(site, 'love.wasm'), 'wb').write(open(os.path.join(src, 'love.wasm'), 'rb').read())
print('parts', parts, 'data', len(data), 'page', len(page))
