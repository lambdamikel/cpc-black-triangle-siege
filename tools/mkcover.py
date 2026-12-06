"""mkcover.py scr inc png -- the BLACK TRIANGLE SIEGE loading screen (CPC mode 0)

An original picture in the manner of an old science fiction film poster:
night over a city of skyscrapers. Out of a glowing vector tunnel in the sky
come the black triangles, a cube and a ring; the triangles hang over the
towers and burn them with red laser beams. From the street a lone cannon
fires back. The game's name at the top. The loader then lets the MCPC's
wire-frame head (LambdaMikel's logo, from The Wrath of the MCPC,
tools/mcpchead.txt) materialise in the sky, behind everything else.

scr: 16384 bytes of screen memory for #C000 (firmware mode 0 layout)
inc: assembler source for the loader: palette, fade-in, the head's segments
png: preview in CPC colours, with the head as it is when loading is done
(and scr with -done: that screen as bytes, for checking the loader)
"""
import sys
import math
import random
import numpy as np
from PIL import Image, ImageDraw

W, H = 160, 200                 # mode 0 pixels; one pixel is 2 units wide
SS = 4                          # supersampling for the shapes
HZ = 186                        # the street: the sky goes down to here

# ink: firmware colour (9 G + 3 R + B, levels 0..2)
INKS = [0, 1, 4, 3, 6, 15, 25,  # 0-6 sky from black to the fires' glow
        8,                      # 7 bright magenta: the ring, the name's depth
        0,                      # 8 black for things in front of the sky
        26,                     # 9 white: stars, the beams' cores
        26, 26, 26,             # 10-12 the corner lights (switched on one by one)
        6,                      # 13 the beams and the red lights (flash)
        20,                     # 14 bright cyan: the tunnel
        22]                     # 15 pastel green: the MCPC's head
SKY = [0, 1, 2, 3, 4, 5, 6]     # the head is drawn over these only
ORANGE, YELLOW = 5, 6
MAG = 7
OBJ = 8
WHITE = 9
LIGHTS = [10, 11, 12]
RED = 13
CYAN = 14
HEAD = 15

BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32


def rgb(c):
    g, r, b = c // 9, c // 3 % 3, c % 3
    lv = (0, 0x70, 0xF0)
    return lv[r], lv[g], lv[b]


def dith(x, y, f):
    """True with density f (ordered dither on mode 0 pixels)"""
    return f > BAYER[y % 4][x % 4]


img = np.zeros((H, W), dtype=np.uint8)
nohead = np.zeros((H, W), dtype=bool)   # sky inks used for other things


def mask_of(draw_fn):
    """coverage >= 1/2 of shapes drawn in units (x 0..320, y 0..200)"""
    im = Image.new('L', (W * SS, H * SS), 0)
    d = ImageDraw.Draw(im)
    draw_fn(d, lambda pts: [(x * SS / 2, y * SS) for x, y in pts])
    a = np.asarray(im, dtype=np.float32).reshape(H, SS, W, SS).mean(axis=(1, 3))
    return a >= 128


def poly(pts):
    return mask_of(lambda d, t: d.polygon(t(pts), fill=255))


def put(x, y, ink):
    if 0 <= x < W and 0 <= y < H:
        img[y, x] = ink


def bres(x0, y0, x1, y1):
    """the pixels of a line between pixel positions"""
    x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
    dx, sx = abs(x1 - x0), 1 if x0 < x1 else -1
    dy, sy = -abs(y1 - y0), 1 if y0 < y1 else -1
    err = dx + dy
    out = []
    while True:
        out.append((x0, y0))
        if x0 == x1 and y0 == y1:
            return out
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy


img = np.zeros((H, W), dtype=np.uint8)
nohead = np.zeros((H, W), dtype=bool)   # sky inks used for other things


# ---------------------------------------------------------------- 3D
F = 200.0                       # focal length (units)


def proj(p):
    X, Y, Z = p
    return 160 + F * X / Z, 100 - F * Y / Z, Z


def at(sx, sy, Z):
    """the point at depth Z that is seen at screen position sx, sy (units)"""
    return np.array([(sx - 160) * Z / F, (100 - sy) * Z / F, Z])


def norm(v):
    v = np.asarray(v, dtype=float)
    return v / np.linalg.norm(v)


def rot(v, yaw, pitch, roll):
    """turn about Y (yaw), then X (pitch), then Z (roll)"""
    x, y, z = v
    c, s = math.cos(yaw), math.sin(yaw)
    x, z = c * x + s * z, -s * x + c * z
    c, s = math.cos(pitch), math.sin(pitch)
    y, z = c * y - s * z, s * y + c * z
    c, s = math.cos(roll), math.sin(roll)
    x, y = c * x - s * y, s * x + c * y
    return np.array([x, y, z])


# ---------------------------------------------------------------- the city
# Where the buildings stand (their roof line per pixel column) is needed
# for the sky's glow and the beams, so it is laid out first.
rnd = random.Random(1978)
roof = np.full(W, HZ)           # front row
back = np.full(W, HZ)           # back row
x = 0
while x < W:
    w = rnd.randint(5, 11)
    t = rnd.randint(128, 158)
    back[x:x + w] = np.minimum(back[x:x + w], t)
    x += w + rnd.randint(0, 2)
blds = []
x = rnd.randint(0, 2)
while x < W - 3:
    w = rnd.choice([7, 8, 9, 10, 11, 12, 14])
    t = rnd.randint(120, 166)
    if 26 <= x <= 52:           # leave room above the cannon
        t = max(t, 160)
    blds.append((x, w, t))
    roof[x:x + w] = np.minimum(roof[x:x + w], t)
    x += w + rnd.choice([1, 2, 2, 3, 4])

# the beams: from these triangles (screen units, depth, size, turn) down
# onto the roofs
CRAFT = [(118, 128, 2400, 120, 2.8, 0.60, -0.05),     # far to near
         (300, 122, 2200, 120, 0.2, 0.62, 0.05),
         (228, 104, 1400, 130, 1.4, 0.64, 0.04),
         (44, 112, 900, 140, 0.5, 0.66, 0.08),
         (170, 118, 640, 140, 2.3, 0.70, -0.07, 8)]
BEAMS = []                      # x (pixels), top, bottom (lines)
for sx, sy, Z, R, *_ in CRAFT:
    bx = int(sx / 2)
    BEAMS.append((bx, int(sy + 2 + 1200 / Z), int(roof[bx - 1:bx + 2].min()) + 1))


def skyval(x, y):
    """position in the sky gradient, 0 = black .. 6.99 = brightest"""
    h = (HZ - y) / HZ           # 1 at the top, 0 at the street
    t = 0.3 + 2.9 * (1 - h) ** 3
    for bx, _, by in BEAMS:     # the fires light the sky above the roofs
        g = math.exp(-((x - bx) / 20) ** 2 - ((y - by) / 38) ** 2)
        t += 3.0 * g
    # smoke from the fires, drifting to the right
    for bx, _, by in BEAMS:
        dy = by - 2 - y
        if dy > 0:
            cx = bx + dy * 0.45 + 2 * math.sin(dy / 7 + bx)
            w = 2 + dy * 0.12
            if abs(x - cx) < w:
                t -= 1.6 * (1 - abs(x - cx) / w) * min(1, dy / 8) * max(0, 1 - dy / 60)
    return max(0.0, min(6.99, t))


for y in range(HZ):
    for x in range(W):
        t = skyval(x, y)
        i = int(t)
        if i < 6 and dith(x, y, t - i):
            i += 1
        img[y, x] = SKY[i]

for _ in range(110):            # stars where the sky is dark enough
    x, y = rnd.randrange(W), rnd.randrange(44, 140)
    if skyval(x, y) < 1.0 and rnd.random() < 0.6:
        img[y, x] = WHITE

# ---------------------------------------------------------------- the tunnel
TM = at(84, 76, 420)            # the mouth's middle
TD = norm(TM / TM[2] + (0, 0.16, 0))   # its axis: away, and a little up
TE1 = norm(np.cross((0, 1, 0), TD))
TE2 = np.cross(TD, TE1)
TS = 58                         # half its width
TN = 9                          # rings, each seen 0.74 times the size of the last
TQ = 0.74
TT = [(TM[2] / TQ ** k - TM[2]) / TD[2] for k in range(TN + 1)]


def tline(a, b, ink, fa, fb, solid=False):
    """a line of the tunnel from 3D a to b, fading from density fa to fb"""
    pa, pb = proj(a), proj(b)
    pts = bres(pa[0] / 2, pa[1], pb[0] / 2, pb[1])
    for i, (x, y) in enumerate(pts):
        f = fa + (fb - fa) * i / max(1, len(pts) - 1)
        if 0 <= x < W and 44 <= y < HZ and (solid or dith(x, y, f)):
            img[y, x] = ink


def tfade(k):
    return max(0.3, min(1.0, 1.25 - k * 0.1))


vp = proj(TM + TD * TT[-1] * 3)     # the glow far inside
for y in range(int(vp[1]) - 7, int(vp[1]) + 8):
    for x in range(int(vp[0] / 2) - 6, int(vp[0] / 2) + 7):
        d = math.hypot((x + 0.5 - vp[0] / 2) * 2, y + 0.5 - vp[1])
        if 0 <= x < W and 44 <= y and d < 12 and dith(x, y, 0.7 * (1 - d / 12) ** 1.4):
            img[y, x] = CYAN if d > 3 else WHITE
for wall in range(4):
    for k in (-1, -1 / 3, 1 / 3):
        if wall == 0:
            off, ink = -TS * TE2 + k * TS * TE1, CYAN
        elif wall == 1:
            off, ink = TS * TE2 - k * TS * TE1, CYAN
        elif wall == 2:
            off, ink = TS * TE1 - k * TS * TE2, MAG
        else:
            off, ink = -TS * TE1 + k * TS * TE2, MAG
        if k == -1:
            ink = CYAN
        a = TM + off
        b = TM + off + TD * TT[-1]
        tline(a, b, ink, 1.0, tfade(TN))
for r in range(TN, -1, -1):
    c = TM + TD * TT[r]
    q = [c - TS * TE1 - TS * TE2, c + TS * TE1 - TS * TE2, c + TS * TE1 + TS * TE2, c - TS * TE1 + TS * TE2]
    f = tfade(r)
    tline(q[0], q[1], CYAN, f, f, r < 2)
    tline(q[2], q[3], CYAN, f, f, r < 2)
    tline(q[1], q[2], MAG, f, f, r < 2)
    tline(q[3], q[0], MAG, f, f, r < 2)
c = TM - TD * 4
q = [c - TS * TE1 - TS * TE2, c + TS * TE1 - TS * TE2, c + TS * TE1 + TS * TE2, c - TS * TE1 + TS * TE2]
for k in range(4):
    tline(q[k], q[(k + 1) % 4], WHITE, 1, 1, True)

# ---------------------------------------------------------------- the cube, the ring
def wire(C, verts, edges, ink, yaw, pitch):
    P = [proj(C + rot(np.array(v, dtype=float), yaw, pitch, 0.2)) for v in verts]
    for a, b in edges:
        for x, y in bres(P[a][0] / 2, P[a][1], P[b][0] / 2, P[b][1]):
            if 0 <= x < W and 0 <= y < HZ:
                img[y, x] = ink
                if ink in SKY:
                    nohead[y, x] = True


Cs = 22
cube = [(x, y, z) for x in (-Cs, Cs) for y in (-Cs, Cs) for z in (-Cs, Cs)]
cedges = [(i, j) for i in range(8) for j in range(i + 1, 8) if bin(i ^ j).count('1') == 1]
wire(at(40, 70, 520), cube, cedges, YELLOW, 0.6, 0.5)
tor, tedges = [], []
for i in range(8):
    u = 2 * math.pi * i / 8
    for j in range(3):
        w = 2 * math.pi * j / 3
        rr = 26 + 9 * math.cos(w)
        tor.append((rr * math.cos(u), 9 * math.sin(w), rr * math.sin(u)))
for i in range(8):
    for j in range(3):
        tedges.append((i * 3 + j, ((i + 1) % 8) * 3 + j))
        tedges.append((i * 3 + j, i * 3 + (j + 1) % 3))
wire(at(136, 64, 560), tor, tedges, MAG, 0.3, 1.0)

# ---------------------------------------------------------------- buildings
for x in range(W):              # the back row, dim
    for y in range(back[x], HZ):
        img[y, x] = OBJ
for x in range(0, W, 2):
    for y in range(back[x] + 3, HZ - 2, 3):
        if rnd.random() < 0.12:
            img[y, x] = 3
            nohead[y, x] = True
for bx, w, t in blds:           # the front row: black, windows lit
    img[t:HZ, bx:min(W, bx + w)] = OBJ
    style = rnd.randint(0, 2)
    for wy in range(t + 2, HZ - 2, 2 if style == 2 else 3):
        for wx in range(bx + 1, min(W, bx + w) - 1, 2):
            r = rnd.random()
            if r < 0.42:
                img[wy, wx] = YELLOW if r < 0.26 else ORANGE
                nohead[wy, wx] = True
    if w >= 10 and rnd.random() < 0.6:     # a mast with a red light
        ax = bx + w // 2
        h = rnd.randint(3, 7)
        img[t - h:t, ax] = OBJ
        img[t - h, ax] = RED
img[HZ:H, :] = OBJ              # the street
for x in range(3, W, 9):
    img[HZ + 2, x] = YELLOW
    nohead[HZ + 2, x] = True

# ---------------------------------------------------------------- the triangles
def light(p, ink, core, halo):
    """a light at unit position p: a solid core and a dithered glow"""
    cx, cy = p[0] / 2, p[1]
    if core < 1.2:
        put(int(cx), int(cy), ink)
        return
    for y in range(int(cy - halo - 2), int(cy + halo + 3)):
        for x in range(int(cx - halo), int(cx + halo + 2)):
            if not (0 <= x < W and 0 <= y < H):
                continue
            d = math.hypot((x + 0.5 - cx) * 2, (y + 0.5 - cy) * 1.1)
            if d <= core:
                img[y, x] = ink
            elif d <= halo * 2 and img[y, x] in (OBJ, MAG) and dith(x, y, 0.55 * (1 - (d - core) / (halo * 2 - core)) ** 1.5):
                img[y, x] = ink
    if core >= 3:               # a short flare left and right
        for dx in (-2, -1, 1, 2):
            put(int(cx) + dx, int(cy), ink)


def craft(sx, sy, Z, R, yaw, pitch, roll, thick=0.0, rim=None):
    """a black triangle seen at sx, sy (units), depth Z, corner radius R"""
    C = at(sx, sy, Z)
    corners, tops = [], []
    for k in range(3):
        a = yaw + k * 2 * math.pi / 3
        v = np.array([R * math.sin(a), 0, R * math.cos(a)])
        corners.append(C + rot(v, 0, pitch, roll))
        tops.append(C + rot(v + (0, thick, 0), 0, pitch, roll))
    low = [proj(p) for p in corners]
    top = [proj(p) for p in tops]
    under = poly([p[:2] for p in low])
    body = under.copy()
    if thick:
        for k in range(3):
            body |= poly([low[k][:2], low[(k + 1) % 3][:2], top[(k + 1) % 3][:2], top[k][:2]])
    img[body] = OBJ
    if rim is not None:
        ys, xs = np.nonzero(body & ~under)
        for y, x in zip(ys, xs):
            if dith(x, y, 0.5):
                img[y, x] = rim
    mid = proj(C)
    scale = R * F / Z           # corner distance on the screen (units)
    for k in range(3):          # the lights sit a little inside the corners
        p = low[k]
        q = (p[0] + (mid[0] - p[0]) * 0.13, p[1] + (mid[1] - p[1]) * 0.13)
        light(q, LIGHTS[k], max(0.8, scale / 9), max(1, scale / 7))
    light(mid, RED, max(0.8, scale / 12), max(1, scale / 6))


for c in CRAFT:
    craft(*c)
craft(96, 86, 640, 40, 0.7, 1.1, 0.25, 4, MAG)     # one coming out of the tunnel

# ---------------------------------------------------------------- the beams
for bx, by0, by1 in BEAMS:
    for y in range(by0, by1):
        for dx in range(-3, 4):
            x = bx + dx
            if not 0 <= x < W:
                continue
            if dx == 0:
                img[y, x] = WHITE
            elif abs(dx) == 1:
                img[y, x] = RED
            elif dith(x, y, 0.45 if abs(dx) == 2 else 0.15) and img[y, x] != OBJ:
                img[y, x] = RED
    for k in range(70):         # where it strikes: fire and sparks
        a = rnd.uniform(0, 2 * math.pi)
        d = rnd.uniform(0, 1) ** 1.5 * 7
        x, y = int(bx + math.cos(a) * d * 0.6), int(by1 + math.sin(a) * d - 1)
        if 0 <= x < W and 0 <= y < H:
            img[y, x] = WHITE if d < 1.5 else YELLOW if d < 3.5 else ORANGE if d < 5.5 else RED
            nohead[y, x] = True
    for y in range(by1 + 1, min(HZ, by1 + 14)):    # the tower burns down from the top
        for x in range(bx - 3, bx + 4):
            if 0 <= x < W and img[y, x] == OBJ and dith(x, y, 0.5 * (1 - (y - by1) / 14)):
                img[y, x] = ORANGE if (x + y) & 1 else YELLOW
                nohead[y, x] = True

# ---------------------------------------------------------------- the cannon
GX, GY = 30, 194                # on the street, its barrel up to the right
dome = [(GX * 2 + 40 * math.cos(a), GY - 22 * math.sin(a)) for a in np.linspace(0, math.pi, 24)]
gun = poly(dome) | poly([(GX * 2 - 48, GY), (GX * 2 + 48, GY), (GX * 2 + 44, GY + 6), (GX * 2 - 44, GY + 6)])
RX, RY = 136, 64                # the ring, the cannon's target (units, lines)
bx0, by0 = GX * 2 + 8, GY - 16
ang = math.atan2(by0 - RY, RX - bx0)
bx1, by1 = bx0 + math.cos(ang) * 64, by0 - math.sin(ang) * 64
nx, ny = math.sin(ang) * 5, math.cos(ang) * 5
barrel = poly([(bx0 - nx, by0 - ny), (bx1 - nx, by1 - ny), (bx1 + nx, by1 + ny), (bx0 + nx, by0 + ny)])
body = gun | barrel
# shaded steel: dark blue, lit warm (red, orange, yellow) by its own fire
# from the upper right and cool (cyan) by the sky from the upper left; the
# barrel glows hot towards the muzzle; seams, rivets and a slit with red
# lights on the dome; hazard stripes on the base
LW = norm([0.6, -0.6, 0.55])            # x right, y down, z out of the picture
LC = norm([-0.55, -0.7, 0.45])
WR = [1, 3, 4, ORANGE, YELLOW, WHITE]   # warm: blue, dark red .. white hot
CR = [OBJ, 1, CYAN]                     # cool: black, blue, cyan
pv = np.array([math.sin(ang), math.cos(ang)])   # across the barrel (lower right)
blen = 64


def steel(x, y, n, base, heat=0.0):
    """dark steel: a hot highlight towards the fire, a cyan sheen from the sky"""
    d = BAYER[y % 4][x % 4] - 0.5
    k = int(4.8 * max(0.0, float(np.dot(n, LW))) ** 6 + heat * 5 + d)
    if k >= 1:
        return WR[min(5, k)]
    cv = base + 1.5 * max(0.0, float(np.dot(n, LC))) ** 3
    return CR[max(0, min(2, int(cv + d)))]


for y, x in zip(*np.nonzero(body)):
    u, v = 2 * x + 1, y + 0.5
    if barrel[y, x] and not gun[y, x]:
        t = (u - bx0) * math.cos(ang) - (v - by0) * math.sin(ang)
        sa = ((u - bx0) * pv[0] + (v - by0) * pv[1]) / 5.0
        sa = max(-1.0, min(1.0, sa))
        nv = np.array([-sa * pv[0], -sa * pv[1], math.sqrt(1 - sa * sa)])
        c = steel(x, y, nv, 0.55, max(0.0, (t / blen - 0.6) / 0.4) * 0.8)
        if abs(t - blen * 0.3) < 1.0 or abs(t - blen * 0.6) < 1.0:
            c = OBJ                     # bands round the barrel
    elif v >= GY:                       # the base: hazard stripes
        c = YELLOW if (x + y // 2) % 4 < 2 else OBJ
    else:
        nx, ny = (u - GX * 2) / 40, (v - GY) / 22
        nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
        c = steel(x, y, norm([nx, ny, nz + 0.1]), 0.25 + 0.7 * (GY - v) / 22)
        if abs(ny + 0.5) < 0.03 or (abs(nx) < 0.02 and ny > -0.5):
            c = OBJ                     # seams
    img[y, x] = c
    nohead[y, x] = True
# rim light on the silhouette: cyan from the sky on the left, the fire's
# orange and yellow on the right
for y, x in zip(*np.nonzero(body)):
    if y >= GY:
        continue
    top = y > 0 and not body[y - 1, x]
    lft = x > 0 and not body[y, x - 1]
    rgt = x < W - 1 and not body[y, x + 1]
    if not (top or lft or rgt):
        continue
    if barrel[y, x] and not gun[y, x]:
        img[y, x] = CYAN if lft or (top and not rgt) else ORANGE if (x + y) & 1 else YELLOW
    else:
        img[y, x] = CYAN if 2 * x + 1 < GX * 2 - 6 else ORANGE if 2 * x + 1 < GX * 2 + 20 else YELLOW
for k in range(-3, 4):                  # rivets along the foot of the dome
    if k:
        img[GY - 3, GX + k * 5] = YELLOW if k > 0 else CYAN
for x in range(GX - 10, GX - 1):        # the slit, its red lights
    for y in (GY - 8, GY - 7):
        img[y, x] = OBJ
for x in (GX - 9, GX - 6, GX - 3):
    img[GY - 8, x] = RED
img[GY - 18, GX + 6] = WHITE            # a glint on the dome
# the shot: a thick beam of fire from the muzzle to the ring, white hot in
# the middle, then yellow, orange and red, with flame tongues along its
# sides; a flash at the muzzle, a fireball where it hits
ux, uy = math.cos(ang), -math.sin(ang)          # along the beam (units, lines)
M = (bx1 + ux * 2, by1 + uy * 2)
LB = math.hypot(RX - M[0], RY - M[1]) - 22
E = (M[0] + ux * LB, M[1] + uy * LB)
FIRE = [WHITE, YELLOW, ORANGE, RED]


def fire_px(x, y, r):
    """r: 0 in the middle .. 1 at the edge; dithered bands, a glow outside"""
    r += (BAYER[y % 4][x % 4] - 0.5) * 0.22
    if r < 1:
        img[y, x] = FIRE[0 if r < 0.24 else 1 if r < 0.5 else 2 if r < 0.75 else 3]
    elif r < 1.7 and dith(x, y, 0.75 * (1.7 - r) / 0.7):
        img[y, x] = RED
    else:
        return
    nohead[y, x] = True


def blast(cx, cy, rad, spikes, ph):
    for y in range(max(0, int(cy - rad * 2)), min(HZ, int(cy + rad * 2) + 1)):
        for x in range(max(0, int((cx - rad * 2) / 2)), min(W, int((cx + rad * 2) / 2) + 1)):
            dx, dy = 2 * x + 1 - cx, y + 0.5 - cy
            a = math.atan2(dy, dx)
            rr = rad * (1 + 0.45 * max(0.0, math.sin(spikes * a + ph)) ** 3)
            fire_px(x, y, math.hypot(dx, dy) / rr)


for y in range(0, HZ):
    for x in range(W):
        px, py = 2 * x + 1 - M[0], y + 0.5 - M[1]
        t = px * ux + py * uy                   # along
        sd = px * uy - py * ux                  # across (signed)
        if not -2 <= t <= LB:
            continue
        side = 1 if sd > 0 else -1
        w = 5.0 + 5.0 * min(1.0, t / 16)        # it widens out of the muzzle
        w *= 1 + 0.28 * math.sin(t * 0.42 + side * 1.9) + 0.14 * math.sin(t * 1.3 + side * 0.7)
        w *= 1 - 0.25 * max(0.0, (t - LB + 10) / 10)
        if abs(sd) < w * 1.8 and t >= 0:
            fire_px(x, y, abs(sd) / w)
for k in range(90):                             # sparks and embers flying off it
    t = rnd.uniform(4, LB)
    sd = rnd.choice((-1, 1)) * rnd.uniform(8, 16) * (0.6 + t / LB)
    x = int((M[0] + ux * t + uy * sd) / 2)
    y = int(M[1] + uy * t - ux * sd + rnd.uniform(-3, 3))
    if 0 <= x < W and 0 <= y < HZ:
        img[y, x] = rnd.choice((YELLOW, ORANGE, ORANGE, RED, RED))
        nohead[y, x] = True
blast(M[0], M[1], 8, 5, 0.4)                    # the muzzle
blast(E[0], E[1], 10, 7, 1.1)                   # the hit
for k in range(60):                             # debris of the blast
    a = rnd.uniform(0, 2 * math.pi)
    d = rnd.uniform(14, 30)
    x, y = int((E[0] + math.cos(a) * d) / 2), int(E[1] + math.sin(a) * d * 0.8)
    if 0 <= x < W and 0 <= y < HZ:
        img[y, x] = rnd.choice((WHITE, YELLOW, ORANGE, RED))
        nohead[y, x] = True

# ---------------------------------------------------------------- the woman
# Invasion's heroine again, on the right, facing us: head and shoulders,
# screaming, her auburn hair wild; a pale off-the-shoulder dress. Lit from
# the left by the cannon's fire and the burning city, a cold rim of cyan on
# her right.


WY = -8                                 # she stands this many lines higher than drawn


def spline(pts, n=5):
    """a closed Catmull-Rom curve through pts"""
    pts = [(x, y + WY) for x, y in pts]
    out = []
    k = len(pts)
    for i in range(k):
        p0, p1, p2, p3 = (np.array(pts[(i + j) % k], dtype=float) for j in (-1, 0, 1, 2))
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(tuple(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                                    + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)))
    return out


LF = norm([-0.75, -0.25, 0.6])          # the fire, from the left
SKIN = [OBJ, 3, 5, 6]                   # black, dark red, orange, pale yellow
HAIR = [OBJ, 3, 4, 5]                   # auburn: black, dark red, red, orange
DRESS = [OBJ, CYAN, WHITE]


def ramp(x, y, b, inks):
    v = min(0.999, max(0.0, b)) * (len(inks) - 1)
    i = int(v)
    if i < len(inks) - 1 and dith(x, y, v - i):
        i += 1
    return inks[i]


def ball(m, cx, cy, rx, ry, inks, lo=0.1, gain=1.0):
    """m shaded as part of an ellipsoid round (cx, cy) (units, lines)"""
    for y, x in zip(*np.nonzero(m)):
        nx, ny = (2 * x + 1 - cx) / rx, (y + 0.5 - cy) / ry
        nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
        n = norm([nx, ny, nz + 0.05])
        img[y, x] = ramp(x, y, gain * max(0.0, float(np.dot(n, LF))) + lo, inks)
        nohead[y, x] = True


def sideshade(m, inks, lo=0.1, gain=1.1):
    """m lit from the left: bright at its left edge in each row"""
    for y, x in zip(*np.nonzero(m)):
        xl = x
        while xl > 0 and m[y, xl - 1]:
            xl -= 1
        xr = x
        while xr < W - 1 and m[y, xr + 1]:
            xr += 1
        sx = (x - xl + 0.5) / (xr - xl + 1)
        img[y, x] = ramp(x, y, gain * (1 - sx) ** 1.3 + lo, inks)
        nohead[y, x] = True


FC = (281, 111 + WY)                       # the middle of her face (units, lines)
hairm = poly(spline([(281, 75), (304, 78), (316, 90), (320, 106), (318, 124), (322, 140), (320, 150),
                     (306, 148), (300, 140), (281, 138), (262, 140), (256, 148), (241, 151), (236, 140),
                     (242, 124), (242, 106), (246, 90), (258, 78)]))
facem = poly(spline([(281, 89), (295, 91), (302, 100), (302, 110), (299, 119), (293, 127), (286, 132),
                     (281, 133), (276, 132), (269, 127), (263, 119), (260, 110), (260, 100), (267, 91)]))
neckm = poly([(273, 126 + WY), (289, 126 + WY), (292, 144 + WY), (270, 144 + WY)])
# her body: below the armpits the torso's own outline runs out round the
# bust and in to the waist; her arms hang a little away from her sides,
# rounded at the shoulders, with the sky between arm and waist
torsom = poly(spline([(270, 140), (292, 140), (308, 145), (313, 152), (311, 160), (313, 168),
                      (315, 177), (312, 186), (306, 194), (306, 202), (312, 212), (250, 212),
                      (256, 202), (256, 194), (250, 186), (247, 177), (249, 168), (251, 160),
                      (249, 152), (254, 145)], 4))
armm = (poly(spline([(246, 145), (253, 150), (252, 160), (249, 170), (247, 180), (245, 190), (243, 200),
                     (241, 212), (224, 212), (227, 200), (229, 188), (230, 176), (231, 164),
                     (236, 152)], 4))
        | poly(spline([(316, 145), (309, 150), (310, 160), (313, 170), (315, 180), (317, 190), (319, 200),
                       (321, 212), (338, 212), (335, 200), (333, 188), (332, 176), (331, 164),
                       (326, 152)], 4)))
bodym = torsom | armm
# the dress: off the shoulders, a low sweetheart neckline over the bust
dressm = poly(spline([(247, 175), (254, 168), (263, 165), (273, 168), (281, 178), (289, 168), (299, 165),
                      (308, 168), (315, 175), (318, 212), (244, 212)], 4)) & torsom & ~armm
bangm = poly(spline([(261, 95), (267, 88), (281, 84), (295, 88), (301, 95), (294, 93), (287, 90), (281, 94),
                     (275, 90), (268, 93)], 4))
rows = np.arange(H)[:, None]
cols = np.arange(W)[None, :]
sideshade(hairm, HAIR, lo=0.1, gain=1.0)


TROW = {}                               # the torso's middle and half width per line
for y in range(H):
    xs_ = np.nonzero(torsom[y])[0]
    if len(xs_):
        TROW[y] = ((xs_[0] + xs_[-1] + 1), (xs_[-1] - xs_[0] + 1))     # units


def chest_h(u, v):
    """the height of her torso and bust over the picture plane: a body
    as wide as its outline at each line, the bust on it; smooth, so that
    the light falls on it without seams"""
    c, w = TROW.get(int(v), (281, 60))
    t = (u - c) / (w + 1)
    h = 18 * math.sqrt(max(0.0, 1 - t * t))
    for cx in (263, 299):                                   # the bust
        d2 = ((u - cx) / 15.0) ** 2 + ((v - 178 - WY) / 13.0) ** 2
        if d2 < 1:
            h += 10 * (1 - d2) ** 1.6
    return h


def chest(m, inks, lo, gain):
    for y, x in zip(*np.nonzero(m)):
        u, v = 2 * x + 1, y + 0.5
        n = norm([-(chest_h(u + 1, v) - chest_h(u - 1, v)) / 2,
                  -(chest_h(u, v + 1) - chest_h(u, v - 1)) / 2, 1.0])
        img[y, x] = ramp(x, y, gain * max(0.0, float(np.dot(n, LB))) + lo, inks)
        nohead[y, x] = True


LB = norm([-0.55, -0.35, 0.75])        # softer on her body: fire and the burning city
chest(torsom & ~dressm & ~armm, SKIN, 0.3, 0.85)
chest(dressm, DRESS, 0.42, 0.75)
sideshade(armm, SKIN, lo=0.25, gain=0.95)
crease = armm & (np.roll(torsom & ~armm, 1, 1) | np.roll(torsom & ~armm, -1, 1)) & (rows > 156 + WY)
img[crease] = OBJ                       # where her arms meet her body
sideshade(neckm, SKIN, lo=0.15, gain=0.9)
FACE = [3, 5, 6]                        # dark red, orange, pale yellow
for y, x in zip(*np.nonzero(facem)):
    nx, ny = (2 * x + 1 - FC[0]) / 26, (y + 0.5 - FC[1]) / 28
    nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
    b = 0.6 * max(0.0, float(np.dot(norm([nx, ny, nz + 0.1]), LF))) + 0.38 - 0.3 * nx - 0.12 * max(0.0, ny)
    img[y, x] = ramp(x, y, b, FACE)
    nohead[y, x] = True
sideshade(bangm, HAIR, lo=0.15)
fig = hairm | facem | neckm | bodym
# strands of hair blown out to the sides
ys, xs = np.nonzero(hairm & ~facem & ~bangm)
for y, x in zip(ys, xs):
    u = 2 * x + 1 - FC[0]
    if (abs(u) * 0.35 + y * 0.6 + 2.5 * math.sin(y / 5)) % 7 < 1.2 and img[y, x] != OBJ:
        img[y, x] = 5 if img[y, x] == 4 else 4
# a dark line where the hair meets her face and neck
edge = (facem | neckm) & ~bangm
ring = hairm & ~edge & (np.roll(edge, 1, 1) | np.roll(edge, -1, 1) | np.roll(edge, 1, 0))
img[ring] = OBJ
edgeb = bangm & ~np.roll(bangm, -1, 0) & facem[np.clip(np.arange(H) + 1, 0, H - 1)]
img[edgeb] = OBJ
# the shadows: under the jaw, the cleavage
for y in range(133 + WY, 137 + WY):
    for x in range(135, 147):
        if neckm[y, x] and dith(x, y, 0.75 - (y - 133 - WY) * 0.15):
            img[y, x] = 3
for y in range(168 + WY, 178 + WY):     # the cleavage, above the neckline
    if torsom[y, 140] and not dressm[y, 140] and dith(140, y, 0.6 + (y - 168 - WY) * 0.05):
        put(140, y, 3)
# her face, front on, pixel work from line 96, columns 130-150 (140 = the
# middle): brows raised at their inner ends, wide eyes with cyan irises
# looking up and white below them, the nose lit from the left, the mouth
# open in a scream (red lips, upper teeth, the tongue), cheekbones
FACEPX = [
    "......rKK...KKr......",     # 96  brows, high, inner ends up
    "....rK.........Kr....",     # 97
    "...r.............r...",     # 98
    ".....oo.......rr.....",     # 99  lids
    "....KKKK.....KKKK....",     # 100 lashes
    ".....WWW.....WWW.....",     # 101 white all round the irises
    ".....WcW.....WcW.....",     # 102
    ".....WKW.....WKW.....",     # 103
    ".....WcW.....WcW.....",     # 104
    ".....WWW.....WWW.....",     # 105
    ".....oro.....ror.....",     # 106
    "...........o.........",     # 107 the nose
    "...........o.........",     # 108
    "...........r.........",     # 109
    "..o........r......r..",     # 110
    "..o.......yr......r..",     # 111
    "..o......r.r......r..",     # 112 nostrils
    "...o.............r...",     # 113
    ".........RrR.........",     # 114 upper lip
    "........RWWWR........",     # 115 teeth
    "........RKKKR........",     # 116
    "........RKKKR........",     # 117
    "........RKKKR........",     # 118
    "........RKKKR........",     # 119
    "........RKKKR........",     # 120
    "........RKrKR........",     # 121 the tongue
    "........RrRrR........",     # 122
    ".........RRR.........",     # 123 lower lip
    ".........oor.........",     # 124
    ".....................",     # 125
    "..........y..........",     # 126 the chin
    ".........oyo.........",     # 127
]
FPINK = {'K': OBJ, 'r': 3, 'R': 4, 'o': 5, 'y': 6, 'W': WHITE, 'c': CYAN}
for r, row in enumerate(FACEPX):
    for c, ch in enumerate(row):
        if ch != '.':
            put(130 + c, 96 + WY + r, FPINK[ch])
# the sky's cold light on her right edges
for y, x in zip(*np.nonzero(fig)):
    if x + 1 < W and not fig[y, x + 1] and dith(x, y, 0.8):
        img[y, x] = CYAN
    elif y > 0 and not fig[y - 1, x] and x > 140 and dith(x, y, 0.5):
        img[y, x] = CYAN

# ---------------------------------------------------------------- the name
GLYPHS = {                      # 'X': a corner that stays square
    'A': ["####", "#..#", "####", "#..#", "#..#"],
    'B': ["X##.", "#..#", "###.", "#..#", "X##."],
    'C': ["####", "#...", "#...", "#...", "####"],
    'E': ["####", "#...", "###.", "#...", "####"],
    'G': ["####", "#...", "#.##", "#..#", "####"],
    'I': ["#", "#", "#", "#", "#"],
    'K': ["#..#", "#.#.", "##..", "#.#.", "#..#"],
    'L': ["#...", "#...", "#...", "#...", "####"],
    'N': ["#..#", "##.#", "#.##", "#..#", "#..#"],
    'O': ["####", "#..#", "#..#", "#..#", "####"],
    'R': ["####", "#..#", "####", "#.#.", "#..#"],
    'S': ["####", "#...", "####", "...#", "####"],
    'T': ["###", ".#.", ".#.", ".#.", ".#."],
    'V': ["X...X", "X...X", "X...X", ".X.X.", "..X.."],
}
face = np.zeros((H, W), dtype=bool)
ftop = np.zeros((H, W))         # each letter's top and bottom line, for the shading
fbot = np.zeros((H, W))


def name_line(text, cw, ch, gap, ty, chamfer):
    """one line of the name: cells of cw pixels by ch lines, centred"""
    total = sum(len(GLYPHS[c][0]) * cw + gap if c != ' ' else 3 * gap for c in text) - gap
    x = (W - total) // 2
    for c in text:
        if c == ' ':
            x += 3 * gap
            continue
        g = GLYPHS[c]
        gw, gh = len(g[0]), len(g)

        def cell(cx, cy):
            return 0 <= cx < gw and 0 <= cy < gh and g[cy][cx] in '#X'
        for cy in range(gh):
            for cx in range(gw):
                if not cell(cx, cy):
                    continue
                for yy in range(ch):
                    for xx in range(cw):
                        cut = False     # cut the outer corners of the strokes
                        for sx, sy, ex, ey in ((-1, -1, xx, yy), (1, -1, cw - 1 - xx, yy), (-1, 1, xx, ch - 1 - yy), (1, 1, cw - 1 - xx, ch - 1 - yy)):
                            if chamfer and g[cy][cx] == '#' and not cell(cx + sx, cy) and not cell(cx, cy + sy) and ex * 2 + ey < 2:
                                cut = True
                        if not cut:
                            py, px = ty + cy * ch + yy, x + cx * cw + xx
                            face[py, px] = True
                            ftop[py, px], fbot[py, px] = ty, ty + ch * 5
        x += gw * cw + gap


name_line("BLACK TRIANGLE", 2, 3, 2, 3, False)
name_line("SIEGE", 4, 4, 4, 21, True)
TITLEBOT = 21 + 20 + 3
depth = np.zeros_like(face)     # extruded down and to the right in magenta
for k in (1, 2, 3):
    depth[k:, k // 2:] |= face[:-k, :W - k // 2]
outline = np.zeros_like(face)
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        outline |= np.roll(np.roll(face | depth, dy, 0), dx, 1)
img[outline] = OBJ
img[depth & ~face] = MAG
ys, xs = np.nonzero(face)
for y, x in zip(ys, xs):
    t = (y - ftop[y, x]) / (fbot[y, x] - ftop[y, x] - 1)    # yellow at the top, red below
    v = 6.0 - 2.6 * t
    i = int(v)
    if dith(x, y, v - i):
        i += 1
    img[y, x] = SKY[min(6, i)]
    if not face[y - 1, x]:
        img[y, x] = WHITE
nohead[:TITLEBOT + 1, :] = True

# the credit line, bottom right, in the head's colour
TINY = {
    '(': [".#", "#.", "#.", "#.", ".#"], ')': ["#.", ".#", ".#", ".#", "#."],
    '0': ["###", "#.#", "#.#", "#.#", "###"], '2': ["###", "..#", "###", "#..", "###"],
    '6': ["###", "#..", "###", "#.#", "###"], 'A': ["###", "#.#", "###", "#.#", "#.#"],
    'B': ["##.", "#.#", "##.", "#.#", "##."], 'C': ["###", "#..", "#..", "#..", "###"],
    'D': ["##.", "#.#", "#.#", "#.#", "##."], 'E': ["###", "#..", "##.", "#..", "###"],
    'I': ["#", "#", "#", "#", "#"], 'K': ["#.#", "#.#", "##.", "#.#", "#.#"],
    'L': ["#..", "#..", "#..", "#..", "###"], 'M': ["#...#", "##.##", "#.#.#", "#...#", "#...#"],
    'U': ["#.#", "#.#", "#.#", "#.#", "###"], '&': [".#..", "#.#.", ".#..", "#.##", ".##."],
    ' ': ["", "", "", "", ""],
}
CREDIT = "(C) 2026 CLAUDE & LAMBDAMIKEL"
CY = 193
cw = sum(max(1, len(TINY[c][0])) + 1 for c in CREDIT) - 1
x = W - cw - 3
cred = np.zeros((H, W), dtype=bool)     # the letters, outlined in black over
for c in CREDIT:                        # whatever is behind them
    g = TINY[c]
    for gy, row in enumerate(g):
        for gx, ch in enumerate(row):
            if ch == '#':
                cred[CY + gy, x + gx] = True
    x += max(1, len(g[0])) + 1
ring_ = np.zeros_like(cred)
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        ring_ |= np.roll(np.roll(cred, dy, 0), dx, 1)
img[ring_ & ~cred] = OBJ
img[cred] = HEAD

# ---------------------------------------------------------------- output


def pixbits(ink, right):
    v = 0
    for bit, sh in ((0, 7), (1, 3), (2, 5), (3, 1)):
        if ink >> bit & 1:
            v |= 1 << (sh - right)
    return v


def scraddr(x, y):
    return 0xC000 + (y // 8) * 80 + (y % 8) * 2048 + x // 2


def screen():
    scr = bytearray(16384)
    for y in range(H):
        for x in range(W):
            scr[scraddr(x, y) - 0xC000] |= pixbits(int(img[y, x]), x & 1)
    return scr



# ---------------------------------------------------------------- the MCPC
HCX, HBOT = 104.5, 140          # middle (pixels) and the line of the chin
HS = 0.64                       # lines per unit (the head is 135 high)
HXS = HS * 0.75 / 1.45 * 1.3    # pixels per unit: Wrath's proportions, a bit
                                # wider for mode 0's coarse pixels


def load_head(path):
    secs, cur = {}, None
    for line in open(path):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        if line in ('HEAD', 'EYES'):
            cur = secs.setdefault(line, [])
            continue
        tok = [t.strip() for t in line.split(',')]
        i = 0
        while i + 1 < len(tok):
            if tok[i] == 'origin':
                cur.append([])
                i += 2
                continue
            x, y = float(tok[i]), float(tok[i + 1])
            i += 2
            if x == -1:
                break
            cur[-1].append((x, y))
    return secs


def rnd2(v):
    return int(math.floor(v + 0.5))


def hpt(x, y, side):
    return rnd2(HCX + side * x * HXS), rnd2(HBOT - y * HS)


secs = load_head(sys.argv[0].rsplit('/', 1)[0] + '/mcpchead.txt')
pairs = []
for poly_ in secs['HEAD'] + secs['EYES']:
    for a, b in zip(poly_, poly_[1:]):
        pairs.append([hpt(*a, 1) + hpt(*b, 1), hpt(*a, -1) + hpt(*b, -1)])
for pr in pairs:
    for x0, y0, x1, y1 in pr:
        assert 0 <= min(x0, x1) and max(x0, x1) < W and TITLEBOT < min(y0, y1) and max(y0, y1) < H


def hplot(x, y):
    if y < HZ and img[y, x] in SKY:
        if nohead[y, x]:
            hits.append((x, y))
        else:
            img[y, x] = HEAD


def hline(x0, y0, x1, y1):
    """the loader's line: Bresenham, every octant"""
    dx, sx = abs(x1 - x0), 1 if x0 < x1 else -1
    ady, sy = abs(y1 - y0), 1 if y0 < y1 else -1
    err = dx - ady
    while True:
        hplot(x0, y0)
        if x0 == x1 and y0 == y1:
            break
        e2 = 2 * err
        if e2 + ady >= 0:
            err -= ady
            x0 += sx
        if dx - e2 >= 0:
            err += dx
            y0 += sy


# where the head would cross a window or a flame, that one stays dark
hits = []
before = img.copy()
for pr in pairs:
    for seg in pr:
        hline(*seg)
img = before
for x, y in hits:
    assert y > TITLEBOT
    img[y, x] = OBJ
open(sys.argv[1], 'wb').write(screen())
hits = []
for pr in pairs:
    for seg in pr:
        hline(*seg)
assert not hits
eyes = []                       # red pupils, 1 pixel by 3 lines, last of all
for side in (1, -1):
    ex, ey = hpt(24, 90.3, side)
    for y in (ey - 1, ey, ey + 1):
        eyes.append((ex, y))
        img[y, ex] = RED
open(sys.argv[1].replace('.scr', '-done.scr'), 'wb').write(screen())

# fade in: blue first, then red, then green; the lights stay off
CAPS = [(1, 0, 0), (1, 1, 0), (1, 1, 1), (2, 1, 1), (2, 2, 1), (2, 2, 2)]
steps = []
for bc, rc, gc in CAPS:
    row = []
    for i, c in enumerate(INKS):
        g, r, b = c // 9, c // 3 % 3, c % 3
        row.append(0 if i in LIGHTS or i == RED else 9 * min(g, gc) + 3 * min(r, rc) + min(b, bc))
    steps.append(row)
with open(sys.argv[2], 'w') as f:
    f.write('; generated by tools/mkcover.py -- do not edit\n')
    f.write('COVSTEPS equ %d\n' % len(steps))
    f.write('COVFADE:\n')
    for row in steps:
        f.write('        db ' + ','.join(str(v) for v in row) + '\n')
    f.write('COVLIGHTS: db %s\n' % ','.join(str(i) for i in LIGHTS))
    f.write('COVRED  equ %d\n' % RED)
    f.write('COVREDC equ %d\n' % INKS[RED])
    f.write('COVREDD equ 3\n')                 # the beams' dim phase: dark red
    f.write('COVWHITE equ %d\n' % INKS[LIGHTS[0]])
    f.write('HZ      equ %d\n' % HZ)
    f.write('HEADSEG:                       ; x0,y0,x1,y1 right half, then left\n')
    for pr in pairs:
        f.write('        db ' + ','.join(str(v) for seg in pr for v in seg) + '\n')
    f.write('        db #FF\n')
    f.write('EYEN    equ %d\n' % len(eyes))
    f.write('EYEPIX:                        ; address, keep mask, ink bits\n')
    for x, y in eyes:
        f.write('        dw #%04X\n        db #%02X,#%02X\n' % (scraddr(x, y), 0xFF ^ (0x55 if x & 1 else 0xAA), pixbits(RED, x & 1)))

pal = [rgb(c) for c in INKS]
out = Image.new('RGB', (W, H))
out.putdata([pal[v] for v in img.flatten()])
out.resize((W * 4, H * 2), Image.NEAREST).save(sys.argv[3])
print('  cover: %d inks used, head: %d segment pairs' % (len(set(img.flatten().tolist())), len(pairs)))
