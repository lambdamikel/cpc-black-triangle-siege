"""mklines.py out.asm -- generate the unrolled line drawing chains, mode 0.

Mode 0, 80-byte lines (160 pixels). A byte holds 2 pixels; pen bit q of the
left pixel is in bit LB[q], of the right pixel in bit RB[q]. A line in one
of the single-bit pens 1, 2, 4, 8 (plane 0-3) is one SET b,(HL) per pixel:
the bit number (the pixel's phase in its byte) is part of the code, so the
chains are laid out so that the phase follows from the code position.

Bresenham without division: A = error, B = major delta, C = minor delta.
Per pixel: plot; A -= minor; on borrow A += major and step the minor axis.

XR (x-major, drawn left to right; up or down by the delta table):
  HL = screen address, SP -> row delta table (DOWN or UP), a y-step is
  POP DE : ADD HL,DE. The body draws 8 pixels (4 bytes) and loops on IXL;
  the last 1-8 pixels run in a tail chain that ends at x1. Tails come in 2
  variants (the phase of x1), entered at the right distance from their end.
  A line can cross a 256-byte boundary within a screen line: INC HL.
YR / YL (y-major, drawn top to bottom, x-step right / left):
  DE = #0800, SP = #C850 (80-#3800: the step from line 7 of a character row
  to line 0 of the next). The body is one character row: 2 phase chains of
  8 rows, the y-step of row r is fixed (SET 3,H / ADD HL,DE / ADD HL,SP).
  It loops on IXL, then the remaining 1-8 rows run in a tail chain (uniform
  ADD HL,DE steps), entered IY bytes from its start.
All chains end with JP LINEDONE. Interrupts must be off (SP is borrowed).
"""
import sys

LB = (7, 3, 5, 1)
RB = (6, 2, 4, 0)
out = []
def emit(s=""):
    out.append(s)

def setop(q, p):
    return f"set {LB[q] if p == 0 else RB[q]},(hl)"

TL = (7, 8)                     # tail length by the phase of its last pixel

def gen_xr(q):
    n = f"XR{q}"
    emit(f"; ---- {n}: x-major, left to right, plane {q}")
    for k in range(8):
        emit(f"{n}_B{k}:")
        if k % 2 == 0 and k > 0:
            emit("        inc hl")
        emit(f"{n}_E{k}:")
        emit(f"        {setop(q, k & 1)}")
        emit("        sub c")
        emit(f"        jr nc,{n}_B{k + 1}")
        emit("        add a,b")
        emit("        pop de")
        emit("        add hl,de")
    emit(f"{n}_B8:")
    emit("        inc hl")
    emit("        dec ixl")
    emit(f"        jp nz,{n}_E0")
    emit(f"{n}_TJ:   jp 0                    ; patched: tail entry")
    for v in range(2):
        L = TL[v]
        for j in range(L):
            emit(f"{n}_T{v}_B{j}:")
            if j % 2 == 0 and j > 0:
                emit("        inc hl")
            emit(f"{n}_T{v}_E{j}:")
            emit(f"        {setop(q, j & 1)}")
            emit("        sub c")
            emit(f"        jr nc,{n}_T{v}_B{j + 1}")
            emit("        add a,b")
            emit("        pop de")
            emit("        add hl,de")
        emit(f"{n}_T{v}_B{L}:")
        emit("        jp LINEDONE")

def xr_tables(q):
    n = f"XR{q}"
    ent = [f"{n}_E{x}" for x in range(8)]
    tl = []
    for x1 in range(8):
        v = x1 & 1
        tl.append(f"{n}_T{v}_E{TL[v] - (x1 + 1)}")
    td = []
    for i in range(64):
        a, b = i >> 3, i & 7
        if b < a:
            td.append("LINEDONE")
        else:
            v = b & 1
            td.append(f"{n}_T{v}_E{TL[v] - (b - a + 1)}")
    return [(f"{n}_BENT", ent), (f"{n}_TLOOP", tl), (f"{n}_TDIR", td)]

def gen_y(q, d):
    n = f"Y{'R' if d > 0 else 'L'}{q}"
    emit(f"; ---- {n}: y-major, top to bottom, x {'right' if d > 0 else 'left'}, plane {q}")
    order = [0, 1] if d > 0 else [1, 0]
    for p in order:
        np_ = (p + d) & 1
        wrap = (p == 1 and d > 0) or (p == 0 and d < 0)
        for r in range(8):
            emit(f"{n}_P{p}_R{r}:")
            emit(f"        {setop(q, p)}")
            if r == 7:
                emit("        add hl,sp")
            elif r % 2 == 0:
                emit("        set 3,h")
            else:
                emit("        add hl,de")
            emit("        sub c")
            emit(f"        jr c,{n}_S{p}_{r}")
        emit(f"{n}_P{p}_R8:")
        emit("        dec ixl")
        emit(f"        jp nz,{n}_P{p}_R0")
        emit(f"        ld de,{n}_T{p}_E0")
        emit("        add iy,de")
        emit("        ld de,#0800")
        emit("        jp (iy)")
        for r in range(8):
            emit(f"{n}_S{p}_{r}:")
            emit("        add a,b")
            if wrap:
                emit("        inc hl" if d > 0 else "        dec hl")
                emit(f"        jp {n}_P{np_}_R{r + 1}")
            else:
                emit(f"        jp {n}_P{np_}_R{r + 1}")
    for p in order:
        np_ = (p + d) & 1
        wrap = (p == 1 and d > 0) or (p == 0 and d < 0)
        for j in range(8):
            emit(f"{n}_T{p}_E{j}:")
            emit(f"        {setop(q, p)}")
            emit("        add hl,de")
            emit("        sub c")
            emit(f"        jr c,{n}_TS{p}_{j}")
        emit(f"{n}_T{p}_E8:")
        emit("        jp LINEDONE")
        for j in range(8):
            emit(f"{n}_TS{p}_{j}:")
            emit("        add a,b")
            if wrap:
                emit("        inc hl" if d > 0 else "        dec hl")
            emit(f"        jp {n}_T{np_}_E{j + 1}")

def y_tables(q, d):
    n = f"Y{'R' if d > 0 else 'L'}{q}"
    # body entry by ((y0&7)<<1)|(x0&1); direct tail (one character row) by (dy<<1)|(x0&1)
    ent = [f"{n}_P{i & 1}_R{i >> 1}" for i in range(16)]
    td = [f"{n}_T{i & 1}_E{7 - (i >> 1)}" for i in range(16)]
    return (n, ent, td)

tables = []
ytabs = []
for q in range(4):
    gen_xr(q)
    tables += xr_tables(q)
for q in range(4):
    for d in (1, -1):
        gen_y(q, d)
        ytabs.append(y_tables(q, d))
emit("LINES_END:")
emit("")
emit("; ---- x-major entry tables (words): BENT by x0&7, TLOOP by x1&7, TDIR by (x0&7)*8+(x1&7)")
for name, ent in tables:
    emit(f"{name}:")
    for i in range(0, len(ent), 8):
        emit("        dw " + ",".join(ent[i:i + 8]))
emit("; ---- y-major entry tables (words): 16 body entries, then 16 direct tail entries")
for n, ent, td in ytabs:
    emit(f"{n}_TAB:")
    for lst in (ent, td):
        for i in range(0, 16, 8):
            emit("        dw " + ",".join(lst[i:i + 8]))
emit("; ---- per plane: XR BENT, TLOOP, TDIR, TJ+1, YR_TAB, YL_TAB")
emit("PLANES:")
for q in range(4):
    emit(f"        dw XR{q}_BENT,XR{q}_TLOOP,XR{q}_TDIR,XR{q}_TJ+1,YR{q}_TAB,YL{q}_TAB")
open(sys.argv[1], "w").write("\n".join(out) + "\n")
