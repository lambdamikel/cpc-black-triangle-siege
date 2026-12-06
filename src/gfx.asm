; ------------------------------------------------------------------ gfx.asm
; Spans, filled triangles, the beams, the gun, dots. All write whole pens
; (not ORed): what is under them is replaced.

hpb:    db 0                    ; the pen byte of spans (both pixels)

; scraddr: C = y, A = byte column -> HL = screen address (back page).
; Keeps BC, DE, IX, IY.
scraddr:
        ld l,c
        ld h,hi(YADL)
        add a,(hl)
        push af
LP_PGA: ld h,hi(YADH_C)
        ld h,(hl)
        pop af
        ld l,a
        ret nc
        inc h
        ret

; nextline: HL one screen line down (within a page). Changes A.
        macro NEXTLINE
        ld a,h
        add a,8
        ld h,a
        and #38
        jr nz,@ok
        ld a,l
        add a,#50
        ld l,a
        ld a,h
        adc a,#C0
        ld h,a
@ok:
        mend

; hspan: C = y, B = x0, D = x1 (0-159, x0 <= x1): pixels set to hpb.
; Keeps IX, IY.
hspan:  ld a,b
        srl a
        ld e,a                  ; first byte column
        push de
        call scraddr
        pop de
        ld a,d
        srl a
        sub e
        ld c,a                  ; bytes after the first
        ld a,b                  ; left mask: x0 odd = the right pixel only
        rra
        ld a,#FF
        jr nc,.l1
        ld a,#55
.l1:    ld b,a
        ld a,d                  ; right mask: x1 even = the left pixel only
        rra
        ld a,#FF
        jr c,.r1
        ld a,#AA
.r1:    ld e,a
        ld a,c
        or a
        jr nz,.m
        ld a,b                  ; one byte: both masks
        and e
        ld b,a
        jp hs_px
.m:     call hs_px
        inc hl
        dec c                   ; C = whole bytes between
        jp z,.e
        ld a,60                 ; into the unrolled run, C bytes from its end
        sub c
        jr nc,.j0
        xor a
.j0:    add a,a
        ld (.j+1),a
        ld a,(hpb)
.j:     jr .j+2
        repeat 60
        ld (hl),a
        inc hl
        rend
.e:     ld b,e
hs_px:  ld a,(hpb)              ; (old and not B) or (pen and B)
        xor (hl)
        and b
        xor (hl)
        ld (hl),a
        ret

; div16: HL / C -> HL, A = remainder (C > 0). Keeps DE.
div16:  xor a
        ld b,16
.l:     add hl,hl
        rla
        jr c,.s
        cp c
        jr c,.n
.s:     sub c
        inc l
.n:     djnz .l
        ret

; ---------------------------------------------------------------- triangles
; trifill: the triangle of the three vertices in VBUF (x, y bytes, on the
; screen) filled with hpb. The vertices are sorted by y; the edges are
; stepped in 8.8 fixed point, the left one in IX, the right one in IY, their
; steps in BC' and DE', the rows left in L'. Which side the middle vertex
; is on is found once.
tcnt:   db 0
trow:   dw 0
tlacc:  dw 0                    ; the long edge, 0-2
tlstp:  dw 0
tside:  db 0                    ; #FF: the short edges are the left ones
tf_stl: dw 0
tf_str: dw 0
trifill:
        push ix
        ld a,(hpb)
        ld (tf_p1+1),a
        ld (tf_p2+1),a
        ld (tf_p3+1),a
        ld (tf_p4+1),a
        ld hl,VBUF              ; sort by y: (0,1), (1,2), (0,1)
        call tf_cs
        ld hl,VBUF+2
        call tf_cs
        ld hl,VBUF
        call tf_cs
        ld a,(VBUF+5)           ; the long edge 0-2
        ld hl,VBUF+1
        sub (hl)
        jp z,tf_out
        ld c,a
        ld a,(VBUF+0)
        ld b,a
        ld a,(VBUF+4)
        call edge
        ld (tlacc),hl
        ld (tlstp),de
        ld a,(VBUF+1)           ; the first row
        ld c,a
        xor a
        call scraddr
        ld (trow),hl
        ld a,(VBUF+0)           ; flat top: the middle vertex left of the top one?
        ld b,a
        ld a,(VBUF+2)
        sub b
        sbc a,a
        ld (tside),a
        ld a,(VBUF+3)           ; the upper part: rows y0 .. y1-1
        ld hl,VBUF+1
        sub (hl)
        jr z,tf_lower
        ld (tcnt),a
        ld c,a
        ld a,(VBUF+0)
        ld b,a
        ld a,(VBUF+2)
        call edge               ; HL = the short edge's start, DE = its step
        push hl
        ld hl,(tlstp)
        ex de,hl
        push hl
        or a                    ; short step < long step: the short edge is left
        sbc hl,de
        ld a,h
        pop hl
        pop bc
        rla
        sbc a,a
        ld (tside),a
        call tf_setup
        call tf_rows
        ld a,(tside)
        or a
        jr z,.l1
        ld (tlacc),iy
        jr tf_lower
.l1:    ld (tlacc),ix
tf_lower:
        ld a,(VBUF+5)           ; the lower part: rows y1 .. y2
        ld hl,VBUF+3
        sub (hl)
        ld c,a
        inc a
        ld (tcnt),a
        ld a,c
        or a
        jr nz,.p3
        inc c
.p3:    ld a,(VBUF+2)
        ld b,a
        ld a,(VBUF+4)
        call edge
        ex de,hl
        ld b,d
        ld c,e
        call tf_setup
        call tf_rows
tf_out: pop ix
        ret

; tf_setup: BC = the short edge's x (8.8), HL = its step; the long one's in
; tlacc, tlstp -> IX, IY, BC', DE', L'
tf_setup:
        ld a,(tside)
        or a
        jr z,.r
        push bc
        pop ix                  ; left: the short edge
        ld iy,(tlacc)
        ld (tf_stl),hl
        ld hl,(tlstp)
        ld (tf_str),hl
        jr .x
.r:     push bc
        pop iy                  ; right: the short edge
        ld ix,(tlacc)
        ld (tf_str),hl
        ld hl,(tlstp)
        ld (tf_stl),hl
.x:     exx
        ld bc,(tf_stl)
        ld de,(tf_str)
        ld a,(tcnt)
        ld l,a
        exx
        ret

; tf_cs: HL = two vertices: swap them if the first lies lower
tf_cs:  inc hl
        ld a,(hl)
        inc hl
        inc hl
        cp (hl)
        dec hl
        dec hl
        dec hl
        ret c
        ret z
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        ld (hl),d
        dec hl
        ld (hl),e
        dec hl
        ld (hl),b
        dec hl
        ld (hl),c
        ret

; tf_rows: L' rows from (trow)
tf_rows:
        ld hl,(trow)
tf_row: push hl
        ld a,iyh                ; right x
        ld b,a
        ld a,ixh                ; left x
        cp b
        jr z,tf_go
        jp nc,tf_done           ; crossed (rounding): nothing
tf_go:  srl a                   ; the left byte; carry: odd x
        ld e,#FF
        jr nc,tf_a
        ld e,#55                ; only its right pixel
tf_a:   ld d,a
        add a,l
        ld l,a
        adc a,h
        sub l
        ld h,a                  ; HL = the first byte
        srl b                   ; the right byte; carry: odd x
        ld c,#FF
        jr c,tf_b
        ld c,#AA                ; only its left pixel
tf_b:   ld a,b
        sub d                   ; bytes after the first
        jr nz,tf_multi
        ld a,e
        and c
        ld e,a
tf_p1:  ld a,0
        xor (hl)
        and e
        xor (hl)
        ld (hl),a
        jp tf_done
tf_multi:
        ld b,a
tf_p2:  ld a,0
        xor (hl)
        and e
        xor (hl)
        ld (hl),a
        inc hl
        ld a,41                 ; B-1 whole bytes between: into the run
        sub b
        jr nc,tf_j0
        xor a
tf_j0:  add a,a
        ld (tf_j+1),a
tf_p3:  ld a,0
tf_j:   jr $+2
        repeat 40
        ld (hl),a
        inc hl
        rend
tf_p4:  ld a,0
        xor (hl)
        and c
        xor (hl)
        ld (hl),a
tf_done:
        pop hl
        NEXTLINE
        exx
        add ix,bc
        add iy,de
        dec l
        exx
        jp nz,tf_row
        ld (trow),hl
        ret

; edge: B = xa, A = xb, C = rows (> 0) -> HL = xa*256+128, DE = step (8.8).
; Keeps BC.
edge:   push bc
        sub b
        push af                 ; sign of dx
        jr nc,.p
        neg
.p:     ld h,a
        ld l,0
        call div16
        pop af
        jr nc,.q
        xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
.q:     ex de,hl
        pop bc
        ld h,b
        ld l,128
        ret

; ---------------------------------------------------------------- dots
; dot: B = x, C = y, A = pen: a light, 2 pixels (the byte of x) on 2 lines.
; Keeps IX, IY.
dot:    push bc
        ld e,a
        ld d,0
        ld hl,PENB
        add hl,de
        ld d,(hl)
        ld a,b
        srl a
        call scraddr
        ld (hl),d
        NEXTLINE
        ld (hl),d
        pop bc
        ret

; pset: B = x, C = y, A = pen: one pixel. Keeps IX, IY, BC.
pset:   push bc
        ld e,a
        ld d,0
        ld hl,PENL
        bit 0,b
        jr z,.l
        ld hl,PENR
.l:     add hl,de
        ld d,(hl)               ; the pen's bits
        ld e,#55                ; keep the other pixel
        bit 0,b
        jr z,.l2
        ld e,#AA
.l2:    ld a,b
        srl a
        call scraddr
        ld a,(hl)
        and e
        or d
        ld (hl),a
        pop bc
        ret

; ---------------------------------------------------------------- beams
; vbeam: B = byte column (0-78), C = y0, E = y1 (y0 <= y1): the laser, 2
; bytes wide (4 pixels: red, core, core, red). Keeps IX, IY.
vbeam:  ld a,e
        sub c
        ret c
        inc a
        push af
        ld a,b
        call scraddr
        pop bc                  ; B = rows
        ld de,(BEAMB)
.l:     ld (hl),e
        inc hl
        ld (hl),d
        dec hl
        NEXTLINE
        djnz .l
        ret

; ---------------------------------------------------------------- gun
; gunsprite: B = x (left pixel), C = y. Keeps IX, IY.
gunsprite:
        ld hl,GUN0
        ld a,8
        bit 0,b
        jr z,.e
        ld hl,GUN1
        ld a,9
.e:     ld (.n+1),a
        push hl
        ld a,b
        srl a
        call scraddr
        pop de
        ld b,GUNH
.r:     push hl
.n:     ld c,8
.b:     ld a,(de)
        ld (hl),a
        inc de
        inc hl
        dec c
        jr nz,.b
        pop hl
        NEXTLINE
        djnz .r
        ret
