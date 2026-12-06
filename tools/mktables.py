"""mktables.py out.inc -- screen address tables, multiplication tables, the
font, the shapes, the tunnel's rings, the gun sprite and the title tune."""
import sys, math

VIEW_H = 200
LB = (7, 3, 5, 1)               # mode 0: pen bit q of the left pixel
RB = (6, 2, 4, 0)               # ... of the right pixel
def pl(p): return sum(1 << LB[q] for q in range(4) if p >> q & 1)
def pr(p): return sum(1 << RB[q] for q in range(4) if p >> q & 1)
def pb(a, b): return pl(a) | pr(b)

def addr(y, base=0xC000):
    return base + (y & 7) * 0x800 + (y >> 3) * 80

o = []
def db(name, vals, per=16):
    if name: o.append(f"{name}:")
    for i in range(0, len(vals), per):
        o.append("        db " + ",".join(f"#{v & 255:02X}" for v in vals[i:i + per]))
def dw(name, vals, per=8):
    if name: o.append(f"{name}:")
    for i in range(0, len(vals), per):
        o.append("        dw " + ",".join(f"#{v & 0xFFFF:04X}" for v in vals[i:i + per]))

ys = range(256)
o.append("        align 256")
db("YADL", [addr(y) & 255 if y < VIEW_H else 0 for y in ys])
db("YADH_C", [addr(y) >> 8 if y < VIEW_H else 0xC0 for y in ys])
db("YADH_8", [(addr(y) >> 8) - 0x40 if y < VIEW_H else 0x80 for y in ys])
# row deltas for the x-major y-steps of the line chains (POP DE : ADD HL,DE);
# one extra entry each, for the step after the last pixel
o.append("        align 256")
dw("DOWN", [addr(y + 1) - addr(y) if y < VIEW_H - 1 else 0 for y in range(VIEW_H + 1)])
o.append("        align 256")
dw("UP", [addr(VIEW_H - 1 - k - 1) - addr(VIEW_H - 1 - k) if k < VIEW_H - 1 else 0 for k in range(VIEW_H + 1)])

o.append("        align 256")
ft = [((m - 256) ** 2) // 4 for m in range(512)]
db("FTL", [v & 255 for v in ft])            # 2 pages
db("FTH", [v >> 8 for v in ft])             # 2 pages
db("SINT", [round(127 * math.sin(2 * math.pi * i / 256)) & 255 for i in range(256)])

# pens: both pixels, the left one, the right one
db("PENB", [pb(p, p) for p in range(16)])
db("PENL", [pl(p) for p in range(16)])
db("PENR", [pr(p) for p in range(16)])
db("BEAMB", [pb(9, 14), pb(14, 9)])          # the laser: red, core, core, red

# ---------------------------------------------------------------- font
# 3x7 capitals and digits in 4x8 cells (2 bytes wide in mode 0): one byte
# per row, bit 3 = the left pixel. Characters 32-95.
F = {
 ' ': ["...", "...", "...", "...", "...", "...", "..."],
 '0': [".#.", "#.#", "#.#", "#.#", "#.#", "#.#", ".#."],
 '1': [".#.", "##.", ".#.", ".#.", ".#.", ".#.", "###"],
 '2': ["##.", "..#", "..#", ".#.", "#..", "#..", "###"],
 '3': ["##.", "..#", "..#", ".#.", "..#", "..#", "##."],
 '4': ["#.#", "#.#", "#.#", "###", "..#", "..#", "..#"],
 '5': ["###", "#..", "#..", "##.", "..#", "..#", "##."],
 '6': [".##", "#..", "#..", "##.", "#.#", "#.#", ".#."],
 '7': ["###", "..#", "..#", ".#.", ".#.", ".#.", ".#."],
 '8': [".#.", "#.#", "#.#", ".#.", "#.#", "#.#", ".#."],
 '9': [".#.", "#.#", "#.#", ".##", "..#", "..#", "##."],
 'A': [".#.", "#.#", "#.#", "###", "#.#", "#.#", "#.#"],
 'B': ["##.", "#.#", "#.#", "##.", "#.#", "#.#", "##."],
 'C': [".##", "#..", "#..", "#..", "#..", "#..", ".##"],
 'D': ["##.", "#.#", "#.#", "#.#", "#.#", "#.#", "##."],
 'E': ["###", "#..", "#..", "##.", "#..", "#..", "###"],
 'F': ["###", "#..", "#..", "##.", "#..", "#..", "#.."],
 'G': [".##", "#..", "#..", "#.#", "#.#", "#.#", ".##"],
 'H': ["#.#", "#.#", "#.#", "###", "#.#", "#.#", "#.#"],
 'I': ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
 'J': ["..#", "..#", "..#", "..#", "..#", "#.#", ".#."],
 'K': ["#.#", "#.#", "##.", "#..", "##.", "#.#", "#.#"],
 'L': ["#..", "#..", "#..", "#..", "#..", "#..", "###"],
 'M': ["#.#", "###", "###", "#.#", "#.#", "#.#", "#.#"],
 'N': ["##.", "#.#", "#.#", "#.#", "#.#", "#.#", "#.#"],
 'O': ["###", "#.#", "#.#", "#.#", "#.#", "#.#", "###"],
 'P': ["##.", "#.#", "#.#", "##.", "#..", "#..", "#.."],
 'Q': [".#.", "#.#", "#.#", "#.#", "#.#", "##.", ".##"],
 'R': ["##.", "#.#", "#.#", "##.", "#.#", "#.#", "#.#"],
 'S': [".##", "#..", "#..", ".#.", "..#", "..#", "##."],
 'T': ["###", ".#.", ".#.", ".#.", ".#.", ".#.", ".#."],
 'U': ["#.#", "#.#", "#.#", "#.#", "#.#", "#.#", "###"],
 'V': ["#.#", "#.#", "#.#", "#.#", "#.#", ".#.", ".#."],
 'W': ["#.#", "#.#", "#.#", "#.#", "###", "###", "#.#"],
 'X': ["#.#", "#.#", ".#.", ".#.", ".#.", "#.#", "#.#"],
 'Y': ["#.#", "#.#", "#.#", ".#.", ".#.", ".#.", ".#."],
 'Z': ["###", "..#", "..#", ".#.", "#..", "#..", "###"],
 '.': ["...", "...", "...", "...", "...", "...", ".#."],
 ',': ["...", "...", "...", "...", "...", ".#.", "#.."],
 '!': [".#.", ".#.", ".#.", ".#.", ".#.", "...", ".#."],
 '?': ["##.", "..#", "..#", ".#.", ".#.", "...", ".#."],
 '-': ["...", "...", "...", "###", "...", "...", "..."],
 ':': ["...", ".#.", "...", "...", "...", ".#.", "..."],
 '%': ["##.", "##.", "..#", ".#.", "#..", ".##", ".##"],
 "'": [".#.", ".#.", "#..", "...", "...", "...", "..."],
 '(': ["..#", ".#.", "#..", "#..", "#..", ".#.", "..#"],
 ')': ["#..", ".#.", "..#", "..#", "..#", ".#.", "#.."],
 '&': [".#.", "#.#", "#.#", ".#.", "#.#", "#.#", ".##"],
 '/': ["..#", "..#", ".#.", ".#.", ".#.", "#..", "#.."],
 '<': ["...", "..#", ".#.", "#..", ".#.", "..#", "..."],
 '>': ["...", "#..", ".#.", "..#", ".#.", "#..", "..."],
 '*': ["...", "###", "###", "###", "###", ".#.", "..."],     # a shield
 '@': ["..#", ".#.", "###", "###", "###", ".#.", "..."],     # a bomb
 '^': ["...", ".#.", ".#.", "###", "###", "#.#", "..."],     # a gun (lives)
}
font = []
for c in range(32, 96):
    g = F.get(chr(c), F[' '])
    for r in range(8):
        font.append(0 if r == 7 else sum(8 >> i for i in range(3) if g[r][i] == '#'))
db("FONT3", font)

# ---------------------------------------------------------------- shapes
# Per shape the vertices (x in mode 0 pixels, y in lines, signed bytes, at
# full size) for 32 steps of its wobble or spin. Mode 0 pixels are about
# 1.85 times as wide as a line is high.
XS, YS = 1 / 1.85, 1 / 1.083
def proj(v):
    return round(v[0] * XS), round(v[1] * YS)
def rx(v, a):
    x, y, z = v; c, s = math.cos(a), math.sin(a)
    return (x, y * c - z * s, y * s + z * c)
def ry(v, a):
    x, y, z = v; c, s = math.cos(a), math.sin(a)
    return (x * c + z * s, y, -x * s + z * c)
def rz(v, a):
    x, y, z = v; c, s = math.cos(a), math.sin(a)
    return (x * c - y * s, x * s + y * c, z)
ext = {}
def shape(name, verts, edges, f):
    if edges:
        o.append(f"{name}_NE equ {len(edges)}")
        o.append(f"{name}_E:")
        for a, b in edges:
            o.append(f"        db {2 * a},{2 * b}")
    o.append(f"{name}_NV equ {len(verts)}")
    o.append(f"{name}_V:")
    mx = my = 0
    for st in range(32):
        t = 2 * math.pi * st / 32
        pts = [proj(f(v, t)) for v in verts]
        for x, y in pts:
            assert -60 <= x <= 60 and -60 <= y <= 60
            mx, my = max(mx, abs(x)), max(my, abs(y))
        o.append("        db " + ",".join(f"{x & 255},{y & 255}" for x, y in pts))
    o.append(f"{name}_HW equ {mx}")
    o.append(f"{name}_HH equ {my}")
    ext[name] = (mx, my)
# the black triangle: apex down, rocking, swaying and turning a little
R = 24                          # turning about the middle of its height
tri = [(R * math.cos(a), R * math.sin(a) - R / 4, 0) for a in (math.pi / 2, math.pi * 7 / 6, math.pi * 11 / 6)]
def ftri(v, t):
    v = rz(v, 0.20 * math.sin(t))
    v = ry(v, 0.30 * math.sin(t + 1.0))
    return rx(v, 0.35 + 0.20 * math.sin(2 * t))
shape("TRI", tri, None, ftri)
C = 11
cube = [(x, y, z) for x in (-C, C) for y in (-C, C) for z in (-C, C)]
cedges = [(i, j) for i in range(8) for j in range(i + 1, 8) if bin(i ^ j).count('1') == 1]
def fcube(v, t):
    v = ry(v, t)
    v = rx(v, 0.45)
    return rz(v, 0.30 * math.sin(t))
shape("CUBE", cube, cedges, fcube)
# per step only the edges of the faces turned towards us (seen from below:
# a face shows if its normal points to +z after the turn): CUBE_FE, 32
# words -> the count, then the pairs (vertex offsets)
o.append("CUBE_FE:")
o.append("        dw " + ",".join(f"CUBE_F{st}" for st in range(32)))
for st in range(32):
    t = 2 * math.pi * st / 32
    vis = set()
    for k in range(3):                          # axis x, y, z = vertex bit 2, 1, 0
        for side in (0, 1):
            n = [0, 0, 0]
            n[k] = 1 if side else -1
            if fcube(tuple(n), t)[2] > 1e-6:
                vis.add((k, side))
    es = []
    for a, b in cedges:
        bit = a ^ b                             # the axis the edge runs along
        ka = {4: 0, 2: 1, 1: 2}[bit]
        faces = [(k, (a >> (2 - k)) & 1) for k in range(3) if k != ka]
        if any(f in vis for f in faces):
            es.append((a, b))
    o.append(f"CUBE_F{st}: db {len(es)}," + ",".join(f"{2 * a},{2 * b}" for a, b in es))
RR, r, NU, NV = 13, 5, 6, 3
tor = []
for i in range(NU):
    u = 2 * math.pi * i / NU
    for j in range(NV):
        w = 2 * math.pi * j / NV
        rr = RR + r * math.cos(w)
        tor.append((rr * math.cos(u), r * math.sin(w), rr * math.sin(u)))
tedges = []
for i in range(NU):
    for j in range(NV):
        tedges.append((i * NV + j, ((i + 1) % NU) * NV + j))
# only the three rings round the big circle: 18 lines (the tube circles cost
# too much to draw)
def ftor(v, t):
    v = ry(v, t)
    v = rx(v, 0.95 + 0.25 * math.sin(t))
    return rz(v, 0.25 * math.sin(t + 0.7))
shape("TOR", tor, tedges, ftor)

# ---------------------------------------------------------------- tunnel
# The portal in the sky: a square tube seen from below, its far end above
# the middle of its mouth. Rings flow out of it: per animation phase (16)
# the rectangles x0,x1,y0,y1 of NRING rings, the farthest first.
MX0, MX1, MY0, MY1 = 50, 110, 12, 56          # the mouth
VX, VY = 80, 22                               # the vanishing point
NRING, NPH = 5, 16
def ring(z):
    f = 1 / (1 + 3.2 * z)
    cx = VX + (80 - VX) * f
    cy = VY + ((MY0 + MY1) / 2 - VY) * f
    hw, hh = (MX1 - MX0) / 2 * f, (MY1 - MY0) / 2 * f
    return round(cx - hw), round(cx + hw), round(cy - hh), round(cy + hh)
rings = []
for ph in range(NPH):
    for k in range(NRING - 1, -1, -1):
        z = (k + 1 - ph / NPH) * 0.30
        rings += ring(z)
o.append(f"NRING   equ {NRING}")
db("RINGS", rings)
far = ring(NRING * 0.30 + 0.15)
o.append(f"TUNX0   equ {MX0}")
o.append(f"TUNX1   equ {MX1}")
o.append(f"TUNY0   equ {MY0}")
o.append(f"TUNY1   equ {MY1}")
o.append(f"TUNVX   equ {VX}")
o.append(f"TUNVY   equ {VY}")
# coming out: scale (127 = full) and y for 48 steps from the far end to the mouth
EMN = 48
ems, emy = [], []
for t in range(EMN):
    z = (1 - t / (EMN - 1)) * 1.6
    f = 1 / (1 + 3.2 * z)
    ems.append(min(127, round(127 * f)))
    emy.append(round(VY + ((MY0 + MY1) / 2 - VY) * f))
o.append(f"EMN     equ {EMN}")
db("EMS", ems)
db("EMY", emy)
# the lines along the tube: mouth point -> far point (corners and middles)
lines = []
mid = lambda a, b: (a + b) // 2
mp = [(MX0, MY0), (mid(MX0, MX1), MY0), (MX1, MY0), (MX1, mid(MY0, MY1)),
      (MX1, MY1), (mid(MX0, MX1), MY1), (MX0, MY1), (MX0, mid(MY0, MY1))]
fx0, fx1, fy0, fy1 = far
fp = [(fx0, fy0), (mid(fx0, fx1), fy0), (fx1, fy0), (fx1, mid(fy0, fy1)),
      (fx1, fy1), (mid(fx0, fx1), fy1), (fx0, fy1), (fx0, mid(fy0, fy1))]
for (a, b), (c, d) in zip(mp, fp):
    lines += [a, b, c, d]
db("TLINES", lines)
o.append(f"TUNMX   equ {mid(MX0, MX1)}")           # the upright ones: x, far ends
o.append(f"TUNFY0  equ {fy0}")
o.append(f"TUNFY1  equ {fy1}")

# ---------------------------------------------------------------- gun
# 16 x 11 pixels, drawn whole (pen 0 around it): x even (8 bytes a row) and
# x odd (9 bytes a row, one pixel to the right)
G = ["........77......",
     ".......7CC......",
     ".......CCC......",
     "......CC7CC.....",
     "......C777C.....",
     ".....CCCCCCC....",
     "...CCCCCCCCCCC..",
     "..CC4CCC9CCC4CC.",
     ".3CCCCCCCCCCCCC3",
     "..33333333333333",
     "...4.4.4..4.4.4."]
GP = {'.': 0, '7': 7, 'C': 12, '4': 4, '9': 9, '3': 3}
o.append("GUNW    equ 16")
o.append("GUNH    equ 11")
for sh in (0, 1):
    data = []
    for row in G:
        px = [GP[c] for c in ("." * sh + row + "." * (2 - sh))][:18]
        nb = 8 + sh
        data += [pb(px[2 * i], px[2 * i + 1]) for i in range(nb)]
    db(f"GUN{sh}", data, 9 if sh else 8)

# ---------------------------------------------------------------- shield
# a dome over the gun (GUNY = 147): points (dx, y), x = the gun's x - SHL + dx,
# and for each dx the line above the dome, where a laser stops
SHL, SHW = 4, 24
sb, st = 147 + 9, 147 - 8
pts = []
for i in range(1201):
    t = math.pi * i / 1200
    p = (round(11.5 + 11.5 * math.cos(t)), round(sb - (sb - st) * math.sin(t)))
    if p not in pts:
        pts.append(p)
k = 1                                   # no point its neighbours touch anyway
while k < len(pts) - 1:
    a, c = pts[k - 1], pts[k + 1]
    if abs(a[0] - c[0]) <= 1 and abs(a[1] - c[1]) <= 1:
        del pts[k]
    else:
        k += 1
top = [min(y for x, y in pts if x == dx) - 1 for dx in range(SHW)]
o.append(f"SHOFS   equ {SHL}")
o.append(f"SHWID   equ {SHW}")
o.append(f"SHN     equ {len(pts)}")
o.append(f"SHY0    equ {st}")
o.append(f"SHY1    equ {sb}")
db("SHDOME", [v for p in pts for v in p])
db("SHTOP", top)

open(sys.argv[1], "w").write("\n".join(o) + "\n")

# ---------------------------------------------------------------- title tune
# AY tone periods (1 MHz clock) for note numbers n = 2.. (C2 = 2); 0 and 1
# are "hold" and "off" in the rows. One row per eighth note: melody, bass,
# chord (the chord's root note, bit 7 set = major). E minor, a march.
o = []
NAMES = {'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'Bb': 10, 'B': 11}
def nn(name):
    midi = 12 * (int(name[-1]) + 1) + NAMES[name[:-1]]
    assert 38 <= midi <= 97, name
    return midi - 36 + 2
dw("NOTETAB", [0, 0] + [round(1e6 / (16 * 440 * 2 ** ((36 + n - 69) / 12))) for n in range(62)])
MEL = """E5 - E5 F#5 G5 - - E5 | C6 - B5 - G5 - E5 - | F#5 - - D5 A5 - F#5 - | B5 - - A5 G5 - F#5 - |
         E5 - E5 F#5 G5 - - B5 | E6 - D6 - C6 - B5 - | A5 - C6 - E6 - D6 C6 | B5 - - - D#5 - F#5 - |
         G5 - - E5 G5 - C6 - | A5 - - F#5 A5 - D6 - | B5 - G5 - E6 - D6 - | D#6 - B5 - F#5 - B5 - |
         C6 - - B5 A5 - E5 - | G5 - - F#5 E5 - C6 - | B5 - - - A5 - F#5 D#5 | E5 - - - off - - - |"""
CHORDS = [('E3', 0), ('C3', 1), ('D3', 1), ('B2', 1), ('E3', 0), ('C3', 1), ('A2', 0), ('B2', 1),
          ('C3', 1), ('D3', 1), ('E3', 0), ('B2', 1), ('A2', 0), ('C3', 1), ('B2', 1), ('E3', 0)]
mel = MEL.replace('|', ' ').split()
assert len(mel) == 8 * len(CHORDS), len(mel)
rows = []
for bar, (root, major) in enumerate(CHORDS):
    rt = nn(root)
    bass = [rt, 0, rt, rt + 12, 0, rt, rt + 7, rt + 12]   # marching
    for step in range(8):
        m = mel[bar * 8 + step]
        mv = 0 if m == '-' else (1 if m == 'off' else nn(m))
        ch = (rt | (0x80 if major else 0)) if step == 0 else 0
        rows += [mv, bass[step], ch]
db("MUSIC", rows + [255])
open(sys.argv[1], "a").write("\n".join(o) + "\n")
print("  shapes (half width, half height):", ext)
