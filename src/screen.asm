; ------------------------------------------------------------------ screen.asm
; Double buffering. Page A = #C000 (R12 #30), page B = #8000 (R12 #20).
; The back page is drawn while the front page is shown; the interrupt sets
; R12 at VSYNC. Everything drawn into the sky registers its box; the next
; time that page comes round, the boxes are cleared back to the sky.

NBOX    equ 56

backpg: db #80                  ; page being drawn: #C0 or #80
nboxC:  db 0                    ; boxes in each page's list
nbox8:  db 0
boxsp:  dw 0

; setpage: A = #C0 or #80, the page drawing goes to
setpage:
        cp #C0
        ld a,hi(YADH_C)
        jr z,.s
        ld a,hi(YADH_8)
.s:     ld (LP_PG1+1),a
        ld (LP_PG2+1),a
        ld (LP_PGC+1),a
        ld (LP_PGD+1),a
        ld (LP_PGA+1),a
        ret

; boxlist: HL = the back page's box list, DE = its count byte
boxlist:
        ld a,(backpg)
        cp #C0
        ld hl,BOXC
        ld de,nboxC
        ret z
        ld hl,BOX8
        ld de,nbox8
        ret

; addbox: B = x0, D = x1 (pixels, may be off the screen: 0-159 kept),
; C = y0, E = y1 (lines 8-199 kept). Signed bytes: x and y over 200 count
; as negative. Keeps IX, IY.
addbox: ld a,b                  ; x0: left of the screen -> 0
        cp 200
        jr c,.a1
        ld b,0
        jr .a2
.a1:    cp 160                  ; right of the screen: nothing
        ret nc
.a2:    ld a,d                  ; x1
        cp 200
        ret nc
        cp 160
        jr c,.a3
        ld d,159
.a3:    ld a,c                  ; y0: above -> 8, below: nothing
        cp 228
        jr c,.a4
        ld c,8
        jr .a5
.a4:    cp 200
        ret nc
        cp 8
        jr nc,.a5
        ld c,8
.a5:    ld a,e                  ; y1: above: nothing, below -> 199
        cp 228
        ret nc
        cp 200
        jr c,.a6
        ld e,199
.a6:    ld a,e
        sub c
        ret c
        ld a,c                  ; across the city's top: two boxes
        cp CITYTOP
        jr nc,.a7
        ld a,e
        cp CITYTOP
        jr c,.a7
        push bc
        push de
        ld e,CITYTOP-1
        call .a7
        pop de
        pop bc
        ld c,CITYTOP
.a7:    ld a,e
        sub c
        inc a
        ld e,a                  ; E = rows
        ld a,d
        cp b
        ret c
        srl b                   ; first byte
        srl d
        inc d                   ; end byte (exclusive)
        ld a,d
        sub b
        bit 0,a
        jr z,.ev
        ld a,d                  ; odd: one more byte, to the right or left
        cp 80
        jr nc,.lf
        inc d
        jr .ev
.lf:    dec b
.ev:    ld a,d
        sub b
        rra                     ; pushes
        ld b,a
        push de
        push bc
        call boxlist
        ld a,(de)
        cp NBOX
        jr nc,.full
        inc a
        ld (de),a
        dec a
        add a,a
        add a,a
        ld e,a
        ld d,0
        add hl,de
        pop bc
        pop de
        ld (hl),d               ; end byte
        inc hl
        ld (hl),b               ; pushes
        inc hl
        ld (hl),c               ; y0
        inc hl
        ld (hl),e               ; rows
        ret
.full:  pop bc
        pop de
        ret

; addbox2: like addbox, but B = x0 and D = x1 are bytes 0-79 and E = y1 is
; at most 199 (no clipping). Keeps IX, IY.
addbox2:
        sla b
        sla d
        inc d
        jp addbox

; clrboxes: clear the back page's boxes to the sky. Boxes in the sky (pen
; 0) step from line to line by adding to SP; boxes in the city's lines take
; the sky's byte of each line (SKYB). Interrupts are let in every 8 lines.
clrboxes:
        call boxlist
        ld a,(de)
        or a
        ret z
        ld b,a
        xor a
        ld (de),a
cb_box: push bc
        ld a,(hl)               ; end byte
        ld (cb_end+1),a
        inc hl
        ld a,(hl)               ; pushes
        inc hl
        ld e,a
        add a,a
        ld (cb_k1+1),a          ; #0800 + 2n: the next line's end
        add a,#50
        ld (cb_k2+1),a          ; #C850 + 2n: across a character row
        ld a,40                 ; into the push run, 40-n from its start
        sub e
        ld e,a
        ld d,0
        push hl
        ld hl,PUSHRUN
        add hl,de
        ld (cb_jp+1),hl
        ld hl,PUSHRUN2
        add hl,de
        ld (cs_jp+1),hl
        pop hl
        ld c,(hl)               ; y0
        inc hl
        ld a,(hl)               ; rows
        inc hl
        ld ixl,a
        push hl
        ld (boxsp),sp
        ld a,c
        cp CITYTOP
        jr nc,cs_row
        ld l,c                  ; the first line's end
LP_PGC: ld h,hi(YADH_C)
        ld b,(hl)
        ld h,hi(YADL)
        ld a,(hl)
cb_end: add a,0
        ld l,a
        ld a,b
        adc a,0
        ld h,a
        ld de,0
        di
cb_row: ld sp,hl
cb_jp:  jp PUSHRUN
PUSHRUN:
        repeat 40
        push de
        rend
        inc c
        ld a,c
        and 7
        jr z,cb_wrap
cb_k1:  ld hl,#0800
        add hl,sp
        dec ixl
        jp nz,cb_row
        jr cb_done
cb_wrap:
cb_k2:  ld hl,#C850
        add hl,sp
        ld sp,(boxsp)
        ei
        nop
        di
        dec ixl
        jp nz,cb_row
cb_done:
        ld sp,(boxsp)
        ei
        pop hl
        pop bc
        dec b
        jp nz,cb_box
        ret
; the city's lines: address and sky byte from the tables, line by line
cs_row: di
cs_line:
        ld l,c
        ld h,hi(SKYB)
        ld e,(hl)
        ld d,e
LP_PGD: ld h,hi(YADH_C)
        ld b,(hl)
        ld h,hi(YADL)
        ld a,(cb_end+1)
        add a,(hl)
        ld l,a
        ld a,b
        adc a,0
        ld h,a
        ld sp,hl
cs_jp:  jp PUSHRUN2
PUSHRUN2:
        repeat 40
        push de
        rend
        inc c
        dec ixl
        jp nz,cs_line
        jr cb_done

; clrsky: clear the sky (lines 8-159) of both pages, and their box lists
clrsky: ld hl,0
        ld (nboxC),hl
        ld a,(backpg)
        push af
        call .one
        ld a,(backpg)
        xor #40
        ld (backpg),a
        call setpage
        call .one
        pop af
        ld (backpg),a
        jp setpage
.one:   ld bc,0*256+8           ; the whole width, lines 8-159, in strips
        ld de,159*256+39
        call addbox
        ld bc,0*256+40
        ld de,159*256+79
        call addbox
        ld bc,0*256+80
        ld de,159*256+119
        call addbox
        ld bc,0*256+120
        ld de,159*256+159
        call addbox
        jp clrboxes
