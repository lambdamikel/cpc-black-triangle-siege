"""mkcity.py out.inc preview.png -- the city at the bottom of the screen.

Lines CITYTOP-199, mode 0: a night sky with a haze over the horizon, a back
row of dim towers, a front row of black skyscrapers with lit windows, and
the street. Writes the screen bytes of those lines (CITY), the line where
the buildings begin in each column (HMAP, 160 bytes), and the sky's byte for
every line (SKYB, 256 bytes: what the sky is cleared to)."""
import sys, random

CITYTOP = 160
GROUND = 196                    # the street: lines 196-199
CITYF = 0.6                     # the city has fallen when this part of it is gone
W, H = 160, 200 - CITYTOP
LB = (7, 3, 5, 1)
RB = (6, 2, 4, 0)
def pb(a, b):
    return sum(1 << LB[q] for q in range(4) if a >> q & 1) | sum(1 << RB[q] for q in range(4) if b >> q & 1)

SKY, MAG, BLK, REDD, YEL, ORA, GREY, BRED, WHITE, FIRE, CYAN = 0, 13, 3, 10, 11, 8, 12, 9, 7, 15, 4

def skypair(y):
    """the two pens of the sky at line y (left, right pixel of a byte)"""
    if y < 176: return (SKY, SKY)
    if y < 184: return (SKY, MAG) if y & 1 else (MAG, SKY)
    if y < 190: return (MAG, MAG)
    return (MAG, REDD) if y & 1 else (REDD, MAG)

rnd = random.Random(1987)
img = [[skypair(CITYTOP + y)[x & 1] for x in range(W)] for y in range(H)]
top = [GROUND] * W

def put(x, y, p):
    if 0 <= x < W and CITYTOP <= y < 200:
        img[y - CITYTOP][x] = p

# the back row: dim towers in the haze
x = 0
while x < W:
    w = rnd.randint(6, 14)
    t = rnd.randint(172, 184)
    for xx in range(x, min(W, x + w)):
        for y in range(t, GROUND):
            put(xx, y, BLK if y > 186 else MAG)
        top[xx] = min(top[xx], t) if xx < W else 0
    for wy in range(t + 2, GROUND - 2, 3):            # a few dim windows
        for wx in range(x + 1, x + w - 1, 2):
            if rnd.random() < 0.25:
                put(wx, wy, REDD)
    x += w + rnd.randint(0, 3)

# the front row: skyscrapers
x = rnd.randint(0, 3)
blds = []
while x < W - 4:
    w = rnd.choice([8, 10, 10, 12, 12, 14, 16])
    t = rnd.randint(163, 182)
    blds.append((x, w, t))
    x += w + rnd.choice([1, 2, 3, 4, 6])
for bx, w, t in blds:
    for xx in range(bx, min(W, bx + w)):
        for y in range(t, GROUND):
            put(xx, y, BLK)
        top[xx] = min(top[xx], t)
    for y in range(t + 1, GROUND):                    # moonlit edge
        put(bx + w - 1, y, GREY if y < t + 14 else MAG)
    style = rnd.randint(0, 2)
    for wy in range(t + 2, GROUND - 1, 3 if style else 2):
        for wx in range(bx + 1, bx + w - 2, 2):
            r = rnd.random()
            if r < 0.45:
                put(wx, wy, YEL if r < 0.30 else ORA)
                if style == 2 and wy + 1 < GROUND - 1:
                    put(wx, wy + 1, YEL if r < 0.30 else ORA)
    if w >= 10 and rnd.random() < 0.6:                # an antenna with a red light
        ax = bx + w // 2
        h = rnd.randint(3, 6)
        for y in range(t - h, t):
            put(ax, y, GREY)
            top[ax] = min(top[ax], y)
        put(ax, t - h, BRED)

# the street
for y in range(GROUND, 200):
    for xx in range(W):
        put(xx, y, BLK)
for xx in range(2, W, 7):
    put(xx, GROUND + 1, YEL if xx % 3 else ORA)

o = [f"CITYTOP equ {CITYTOP}", f"GROUND  equ {GROUND}", "CITY:"]
data = []
for y in range(H):
    row = img[y]
    data += [pb(row[2 * i], row[2 * i + 1]) for i in range(80)]
for i in range(0, len(data), 16):
    o.append("        db " + ",".join(f"#{v:02X}" for v in data[i:i + 16]))
o.append("HMAP0:")
for i in range(0, W, 16):
    o.append("        db " + ",".join(str(v) for v in top[i:i + 16]))
tot = sum(GROUND - t for t in top)
o.append(f"CITYTOT equ {tot}")
o.append(f"CITYDIV equ {round(tot * CITYF / 100)}")   # the city falls when this much is gone
o.append("        align 256")
o.append("SKYB:")
sky = [pb(*skypair(y)) if CITYTOP <= y < 200 else 0 for y in range(256)]
for i in range(0, 256, 16):
    o.append("        db " + ",".join(f"#{v:02X}" for v in sky[i:i + 16]))
open(sys.argv[1], "w").write("\n".join(o) + "\n")

# preview with the game's inks (firmware colours)
INKS = [1, 24, 8, 0, 20, 24, 8, 26, 15, 6, 3, 24, 13, 4, 16, 15]
def rgb(f):
    v = (0, 128, 255)
    return (v[(f // 3) % 3], v[f // 9], v[f % 3])
from PIL import Image
im = Image.new("RGB", (W, H))
for y in range(H):
    for xx in range(W):
        im.putpixel((xx, y), rgb(INKS[img[y][xx]]))
im.resize((W * 4, H * 2), Image.NEAREST).save(sys.argv[2])
print(f"  city: {len(blds)} skyscrapers, {tot} building pixels")
