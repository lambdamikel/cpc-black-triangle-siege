; ------------------------------------------------------------------ line.asm
; drawline: B=x0 C=y0 D=x1 E=y1 (x 0-159, y 0-199; a line with an end off
; that range is not drawn), in the plane chosen by setplane (pen 1, 2, 4 or
; 8, ORed in) and the page chosen by setpage. Disables interrupts while the
; chain runs (SP is borrowed). Keeps IX? no: all registers changed but IX.

ldx:    db 0
ldy:    db 0
lsp:    dw 0
savesp: dw 0

drawline:
        ld a,b
        cp 160
        ret nc
        ld a,d
        cp 160
        ret nc
        ld a,c
        cp 200
        ret nc
        ld a,e
        cp 200
        ret nc
        push ix
        di
        ld (savesp),sp
        ld a,d
        sub b
        jr nc,DL_DXP
        ld a,b                  ; x1 < x0: swap the points
        ld b,d
        ld d,a
        ld a,c
        ld c,e
        ld e,a
        ld a,d
        sub b
DL_DXP: ld (ldx),a              ; dx >= 0, (B,C) left point, (D,E) right point
        ld l,a
        ld a,e
        sub c
        jr c,DL_UP
        ld (ldy),a
        cp l
        jr z,DL_XDN
        jp nc,DL_YR
DL_XDN: ld a,c                  ; x-major down: SP = DOWN + 2*y0
        add a,a
        ld l,a
        ld a,hi(DOWN)
        adc a,0
        ld h,a
        jr DL_XC
DL_UP:  neg
        ld (ldy),a
        cp l
        jr z,DL_XUP
        jp nc,DL_YL
DL_XUP: ld a,199                ; x-major up: SP = UP + 2*(199-y0)
        sub c
        add a,a
        ld l,a
        ld a,hi(UP)
        adc a,0
        ld h,a
DL_XC:  ld (lsp),hl
        ld a,b
        xor d
        and #F8
        jr nz,DL_XLOOP
        ld a,b                  ; one 8-pixel group: tail entry by (x0&7, x1&7)
        and 7
        add a,a
        add a,a
        add a,a
        ld l,a
        ld a,d
        and 7
        or l
        add a,a
        ld l,a
        ld h,0
LP_XTD: ld de,0                 ; patched: TDIR
        add hl,de
        ld a,(hl)
        ld iyl,a
        inc hl
        ld a,(hl)
        ld iyh,a
        jr DL_XGO
DL_XLOOP:
        ld a,d                  ; IXL = (x1>>3)-(x0>>3) groups
        rrca
        rrca
        rrca
        and 31
        ld l,a
        ld a,b
        rrca
        rrca
        rrca
        and 31
        ld h,a
        ld a,l
        sub h
        ld ixl,a
        ld a,d                  ; the tail after the loop, by x1&7
        and 7
        add a,a
        ld l,a
        ld h,0
LP_XTL: ld de,0                 ; patched: TLOOP
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
LP_XTJ: ld (0),de               ; patched: the chain's TJ+1
        ld a,b                  ; body entry by x0&7
        and 7
        add a,a
        ld l,a
        ld h,0
LP_XBE: ld de,0                 ; patched: BENT
        add hl,de
        ld a,(hl)
        ld iyl,a
        inc hl
        ld a,(hl)
        ld iyh,a
DL_XGO: ld l,c                  ; HL = screen address of (x0,y0)
        ld h,hi(YADL)
        ld a,b
        srl a
        add a,(hl)
        ld e,a
LP_PG1: ld h,hi(YADH_C)
        ld a,(hl)
        adc a,0
        ld h,a
        ld l,e
        ld a,(ldy)
        ld c,a
        ld a,(ldx)
        ld b,a
        srl a                   ; error = dx/2
        ld sp,(lsp)
        jp (iy)

DL_YL:  ld a,b                  ; y-major going up to the right = down to the left
        ld b,d                  ; from the right point
        ld d,a
        ld a,c
        ld c,e
        ld e,a
LP_YLT: ld hl,0                 ; patched: YL_TAB
        jr DL_YC
DL_YR:
LP_YRT: ld hl,0                 ; patched: YR_TAB
DL_YC:  push hl                 ; (B,C) top point, E = bottom y
        ld a,c
        xor e
        and #F8
        jr nz,DL_YLOOP
        ld a,(ldy)              ; one character row: direct tail by (dy, x0&1)
        add a,a
        ld l,a
        ld a,b
        and 1
        or l
        add a,16
        jr DL_YE
DL_YLOOP:
        ld a,c                  ; IXL = (y1>>3)-(y0>>3) character rows
        and #F8
        ld l,a
        ld a,e
        and #F8
        sub l
        rrca
        rrca
        rrca
        ld ixl,a
        ld a,e                  ; IY = 6*(7-(y1&7)): tail entry offset
        cpl
        and 7
        ld l,a
        add a,a
        add a,l
        add a,a
        ld iyl,a
        ld iyh,0
        ld a,c                  ; body entry by (y0&7, x0&1)
        and 7
        add a,a
        ld l,a
        ld a,b
        and 1
        or l
DL_YE:  add a,a
        ld l,a
        ld h,0
        pop de
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (DL_YJ+1),hl
        ld l,c                  ; HL = screen address of (x0,y0)
        ld h,hi(YADL)
        ld a,b
        srl a
        add a,(hl)
        ld e,a
LP_PG2: ld h,hi(YADH_C)
        ld a,(hl)
        adc a,0
        ld h,a
        ld l,e
        ld a,(ldx)
        ld c,a
        ld a,(ldy)
        ld b,a
        srl a                   ; error = dy/2
        ld de,#0800
        ld sp,#C850
DL_YJ:  jp 0

LINEDONE:
        ld sp,(savesp)
        ei
        pop ix
        ret

; setplane: A = plane 0-3 (pen 1, 2, 4, 8). Keeps IX, IY.
curpl:  db #FF
setplane:
        ld hl,curpl
        cp (hl)
        ret z
        ld (hl),a
        add a,a                 ; 12 bytes per plane
        add a,a
        ld l,a
        add a,a
        add a,l
        ld l,a
        ld h,0
        ld de,PLANES
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LP_XBE+1),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LP_XTL+1),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LP_XTD+1),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LP_XTJ+2),de         ; (ED 53 nn nn)
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LP_YRT+1),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (LP_YLT+1),de
        ret
