; ------------------------------------------------------------------ city.asm
; The city: lines CITYTOP-199 of both pages, never cleared. HMAP holds the
; line where the buildings begin in each column (GROUND where there are
; none). A laser eats the city from the top: the top pixel of the column
; turns into sky, the one under it starts to burn (pen 15, cycled).

citypc: db 100                  ; percent left
pccnt:  db CITYDIV              ; pixels to the next percent

; cityinit: the city into both pages, HMAP
cityinit:
        ld hl,HMAP0
        ld de,HMAP
        ld bc,160
        ldir
        ld a,100
        ld (citypc),a
        ld a,CITYDIV
        ld (pccnt),a
        ld hl,YADH_C
        call .pg
        ld hl,YADH_8
.pg:    ld a,h
        ld (.h+1),a
        ld de,CITY
        ld c,CITYTOP
.l:     ld l,c
        ld h,hi(YADL)
        ld a,(hl)
.h:     ld h,0                  ; patched: the page's high byte table
        ld h,(hl)
        ld l,a
        ex de,hl
        push bc
        ld bc,80
        ldir
        pop bc
        ex de,hl
        inc c
        ld a,c
        cp 200
        jr nz,.l
        ret

; carve: B = x (0-159): the city in that column loses its top pixel.
; Keeps IX, IY.
carve:  ld a,b
        cp 160
        ret nc
        ld e,a
        ld d,0
        ld hl,HMAP
        add hl,de
        ld a,(hl)
        cp GROUND
        ret nc
        inc (hl)
        ld c,a                  ; the top pixel -> sky
        push bc
        ld l,c
        ld h,hi(SKYB)
        ld a,(hl)
        call cpix
        pop bc
        inc c                   ; the one under it burns
        ld a,c
        cp GROUND
        jr nc,.hp
        ld a,(PENB+15)
        call cpix
.hp:    ld hl,pccnt             ; one percent gone every CITYDIV pixels
        dec (hl)
        ret nz
        ld (hl),CITYDIV
        ld hl,citypc
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ld a,2
        ld (hudct),a
        ret nz
        jp landed               ; 0%: the city has fallen

; cpix: B = x, C = y, A = a byte in the pen wanted (both pixels): the
; pixel set in both pages. Keeps BC.
cpix:   ld d,a
        ld e,#AA                ; the pixel's bits
        bit 0,b
        jr z,.l
        ld e,#55
.l:     ld a,d
        and e
        ld d,a                  ; D = the new bits
        ld a,e
        cpl
        ld e,a                  ; E = keep the other pixel
        ld a,b
        srl a
        push bc
        ld l,c
        ld h,hi(YADL)
        add a,(hl)
        ld c,a                  ; low byte
        ld h,hi(YADH_C)
        ld a,(hl)
        adc a,0
        ld h,a
        ld l,c
        ld a,(hl)
        and e
        or d
        ld (hl),a
        res 6,h                 ; #C000 -> #8000
        ld a,(hl)
        and e
        or d
        ld (hl),a
        pop bc
        ret
