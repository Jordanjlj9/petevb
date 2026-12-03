#!/usr/bin/env python3
"""vidcut: turn a stretch of the reference video into a small "patch video" that WeirdVideo.lua
plays back exactly, frame for frame, without the textboxes (the game draws those itself).

  python3 tools/vidcut.py VIDEO T0 T1 --name NAME [--start-black] [--no-textbox-mask]

Writes assets/sprites/weird/vid/NAME_<n>.png (atlases of patches) and vid/NAME.lua.

How it works: the player keeps a 320x240 canvas. Every video frame (24 fps, native pixels) is
compared with what the canvas shows; if the whole picture moved (a camera pan) the canvas is
scrolled first, then only the rectangles that still differ are drawn over it. Wherever a textbox
covers the picture in the video, nothing is updated (the game's own textbox sits there).
"""
import argparse, subprocess, os, hashlib, numpy as np, cv2
from PIL import Image
from scipy import ndimage

ap = argparse.ArgumentParser()
ap.add_argument("video"); ap.add_argument("t0", type=float); ap.add_argument("t1", type=float)
ap.add_argument("--name", required=True)
ap.add_argument("--root", default=".")
ap.add_argument("--thresh", type=int, default=45)
ap.add_argument("--start-black", action="store_true")
ap.add_argument("--no-textbox-mask", action="store_true")
ap.add_argument("--atlas", type=int, default=2048)
ap.add_argument("--unlabel", action="append", default=[],
                help="T0:T1:W:H - the video's song label sits in the top-left W x H native px from T0 to T1;"
                     " those rows are filled from the row under them instead")
ap.add_argument("--k", type=int, default=2, help="grid: 1 = native 320x240, 2 = the game's 640x480 (cameras move by half pixels)")
a = ap.parse_args()
K = a.k
W, H = 320 * K, 240 * K

raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-ss", str(a.t0), "-to", str(a.t1), "-i", a.video,
                      "-vf", "crop=1440:1080:240:0,scale=%d:%d:flags=neighbor" % (W, H), "-f", "rawvideo",
                      "-pix_fmt", "rgb24", "-"], capture_output=True).stdout
fr = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3).copy()
N = fr.shape[0]
for spec in a.unlabel:
    lt0, lt1, lw, lh = (float(v) for v in spec.split(":"))
    lw, lh = int(lw) * K, int(lh) * K
    for i in range(N):
        t = a.t0 + i / 24.0
        if lt0 <= t <= lt1:
            fr[i, :lh, :lw] = fr[i, lh:lh + 1, :lw]

def textbox_mask(f):
    m = np.zeros((H, W), bool)
    if a.no_textbox_mask:
        return m
    g = f.astype(int).mean(2)
    for y0, rect in ((161, (156, 240)), (4, (0, 86))):
        for yy in range((y0 - 2) * K, (y0 + 3) * K):
            if 0 <= yy < H and (g[yy, 20 * K:300 * K] > 190).mean() > 0.85:
                # (a box has a black inside; a plain white screen doesn't)
                inside = g[(y0 + 8) * K:(y0 + 60) * K, 60 * K:300 * K]
                if (inside < 60).mean() > 0.6:
                    m[rect[0] * K:rect[1] * K, 6 * K:314 * K] = True
                break
    return m

cur = np.zeros((H, W, 3), np.int16)
ops = []          # per frame: (dx, dy, [patch ids with positions])
patches = {}      # hash -> (id, array)
plist = []

def add_patch(arr):
    h = hashlib.md5(arr.tobytes() + str(arr.shape).encode()).hexdigest()
    if h not in patches:
        patches[h] = len(plist)
        plist.append(arr)
    return patches[h]

for i in range(N):
    f = fr[i].astype(np.int16)
    tb = textbox_mask(fr[i])
    dx = dy = 0
    if i > 0:
        g0 = cur.mean(2).astype(np.float32); g1 = f.mean(2).astype(np.float32)
        valid = ~tb
        rows = np.where(valid.all(1))[0]
        if len(rows) > 40 * K:
            r0, r1 = rows.min(), rows.max() + 1
            (sx, sy), resp = cv2.phaseCorrelate(g0[r0:r1], g1[r0:r1])
            cdx, cdy = int(round(sx)), int(round(sy))
            if (cdx or cdy) and abs(cdx) < 80 * K and abs(cdy) < 80 * K:
                shifted = np.zeros_like(cur)
                ys0, ys1 = max(0, cdy), min(H, H + cdy); xs0, xs1 = max(0, cdx), min(W, W + cdx)
                shifted[ys0:ys1, xs0:xs1] = cur[ys0 - cdy:ys1 - cdy, xs0 - cdx:xs1 - cdx]
                ok = np.zeros((H, W), bool); ok[ys0:ys1, xs0:xs1] = True
                d_no = ((np.abs(f - cur).sum(2) > a.thresh) & valid).sum()
                d_sh = ((np.abs(f - shifted).sum(2) > a.thresh) & valid & ok).sum() + (~ok & valid).sum() * 0.5
                if d_sh < d_no * 0.6:
                    dx, dy = cdx, cdy
                    cur = shifted
                    cur[~ok] = -999   # exposed: must be redrawn
    diff = (np.abs(f - cur).sum(2) > a.thresh) & ~tb
    if i == 0 and not a.start_black:
        diff = ~tb
    lab, n = ndimage.label(ndimage.binary_dilation(diff, iterations=2))
    boxes = []
    if n:
        objs = ndimage.find_objects(lab)
        sizes = ndimage.sum(diff, lab, range(1, n + 1))
        for k, sl in enumerate(objs):
            if sizes[k] < 3:
                continue
            boxes.append([sl[1].start, sl[0].start, sl[1].stop, sl[0].stop])
    # merge overlapping / near boxes
    merged = True
    while merged and len(boxes) > 1:
        merged = False
        out = []
        while boxes:
            b = boxes.pop()
            for o in out:
                if b[0] <= o[2] + 4 and o[0] <= b[2] + 4 and b[1] <= o[3] + 4 and o[1] <= b[3] + 4:
                    o[0], o[1], o[2], o[3] = min(o[0], b[0]), min(o[1], b[1]), max(o[2], b[2]), max(o[3], b[3])
                    merged = True
                    break
            else:
                out.append(b)
        boxes = out
    area = sum((b[2] - b[0]) * (b[3] - b[1]) for b in boxes)
    if area > 0.55 * W * H:
        boxes = [[0, 0, W, H]]
    plist_frame = []
    for x0, y0, x1, y1 in boxes:
        reg = f[y0:y1, x0:x1].copy()
        keep = tb[y0:y1, x0:x1]
        if keep.any():
            old = cur[y0:y1, x0:x1]
            reg[keep] = np.where(old[keep] < 0, 0, old[keep])
        reg = np.clip(reg, 0, 255).astype(np.uint8)
        pid = add_patch(reg)
        plist_frame.append((pid, x0, y0))
        cur[y0:y1, x0:x1] = reg
    cur[cur < 0] = 0
    ops.append((dx, dy, plist_frame))

# pack patches into atlases (shelf packing, tallest first)
order = sorted(range(len(plist)), key=lambda k: -plist[k].shape[0])
S = a.atlas
atlases, place = [], {}
x = y = shelf = 0
canvas = None
def new_atlas():
    global canvas, x, y, shelf
    canvas = np.zeros((S, S, 3), np.uint8)
    atlases.append(canvas)
    x = y = shelf = 0
new_atlas()
for k in order:
    h, w = plist[k].shape[:2]
    if w > S or h > S:
        raise SystemExit("patch too big for the atlas")
    if x + w > S:
        x, y, shelf = 0, y + shelf + 1, 0
    if y + h > S:
        new_atlas()
    canvas[y:y + h, x:x + w] = plist[k]
    place[k] = (len(atlases), x, y, w, h)
    x += w + 1
    shelf = max(shelf, h)

outdir = os.path.join(a.root, "assets/sprites/weird/vid")
os.makedirs(outdir, exist_ok=True)
for f in os.listdir(outdir):
    if f.startswith(a.name + "_") and f.endswith(".png"):
        os.remove(os.path.join(outdir, f))
for n, c in enumerate(atlases):
    used = c.any(2).any(1)
    hmax = int(np.where(used)[0].max()) + 1 if used.any() else 1
    Image.fromarray(c[:hmax]).save(os.path.join(outdir, "%s_%d.png" % (a.name, n + 1)), optimize=True)
os.makedirs(os.path.join(a.root, "vid"), exist_ok=True)
with open(os.path.join(a.root, "vid", a.name + ".lua"), "w") as o:
    o.write("-- generated by tools/vidcut.py from the video %.3f-%.3f: per frame (24 fps) a scroll and\n" % (a.t0, a.t1))
    o.write("-- the patches to draw: { dx, dy, atlas, qx, qy, w, h, x, y, atlas, ... }\n")
    o.write("return {\n    name = %r,\n    atlases = %d,\n    t0 = %.4f,\n    scale = %d,\n    frames = {\n" % (a.name, len(atlases), a.t0, 2 // K))
    for dx, dy, pl in ops:
        parts = [str(dx), str(dy)]
        for pid, px, py in pl:
            at, qx, qy, w, h = place[pid]
            parts += [str(at), str(qx), str(qy), str(w), str(h), str(px), str(py)]
        o.write("        { %s },\n" % ", ".join(parts))
    o.write("    },\n}\n")
tot = sum(os.path.getsize(os.path.join(outdir, "%s_%d.png" % (a.name, n + 1))) for n in range(len(atlases)))
print("%s: %d frames, %d patches, %d atlases, %.1f KB png, scrolls %d" % (
    a.name, N, len(plist), len(atlases), tot / 1024, sum(1 for o in ops if o[0] or o[1])))
