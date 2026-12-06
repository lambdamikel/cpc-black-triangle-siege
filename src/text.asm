; ------------------------------------------------------------------ text.asm
; Two fonts: the small 3x7 one (FONT3, 4x8 cells, 2 bytes wide) for the
; panel, and the ROM font (8x8, 4 bytes wide) for messages and the title.
; Text is written whole: its background is pen 0.

T2:     db 0,0,0,0              ; pixel pairs 00, 01, 10, 11 in the text pen

; settpen: A = pen. Keeps BC, DE, IX, IY.
settpen:
        push de
        ld e,a
        ld d,0
        ld hl,PENL
        add hl,de
        ld a,(hl)               ; left pixel
        ld hl,PENR
        add hl,de
        ld e,(hl)               ; right pixel
        ld hl,T2
        ld (hl),0
        inc hl
        ld (hl),e
        inc hl
        ld (hl),a
        inc hl
        or e
        ld (hl),a
        pop de
        ret

; pair: A = 2-bit pair -> A = the byte. Keeps BC, DE, HL? (uses IY? no)
        macro PAIR
        push hl
        ld hl,T2
        add a,l
        ld l,a
        jr nc,@n
        inc h
@n:     ld a,(hl)
        pop hl
        mend

; puts3at: HL = text (0 ends it), E = byte column, C = y. Keeps IX, IY.
puts3at:
.ch:    ld a,(hl)
        or a
        ret z
        inc hl
        push hl
        push bc
        push de
        sub 32
        cp 64
        jr c,.ok
        xor a
.ok:    ld l,a                  ; glyph = FONT3 + 8*(c-32)
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,FONT3
        add hl,de
        ex de,hl                ; DE = glyph
        pop hl                  ; L = byte column
        push hl
        ld a,l
        call scraddr
        ld b,8
.r:     ld a,(de)
        inc de
        push af
        rrca
        rrca
        and 3
        PAIR
        ld (hl),a
        inc hl
        pop af
        and 3
        PAIR
        ld (hl),a
        dec hl
        NEXTLINE
        djnz .r
        pop de
        pop bc
        pop hl
        inc e
        inc e
        jr .ch

; putsbig: HL = text (0 ends it), E = byte column, C = y: the ROM font,
; 4 bytes a character. D = rows a font row (1 or 2: double height).
; Keeps IX, IY.
putsbig:
.ch:    ld a,(hl)
        or a
        ret z
        inc hl
        push hl
        push bc
        push de
        sub 32
        ld l,a                  ; glyph = FONT8 + 8*(c-32)
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,FONT8
        add hl,de
        ex de,hl
        pop hl
        push hl
        ld a,h
        ld (.dh+1),a
        ld a,l
        call scraddr
        ld b,8
.r:     ld a,(de)
        inc de
.dh:    ld c,1
.rr:    push af
        push af
        rlca
        rlca
        and 3
        PAIR
        ld (hl),a
        inc hl
        pop af
        rrca
        rrca
        rrca
        rrca
        and 3
        PAIR
        ld (hl),a
        inc hl
        pop af
        push af
        rrca
        rrca
        and 3
        PAIR
        ld (hl),a
        inc hl
        pop af
        push af
        and 3
        PAIR
        ld (hl),a
        dec hl
        dec hl
        dec hl
        NEXTLINE
        pop af
        dec c
        jr nz,.rr
        djnz .r
        pop de
        pop bc
        pop hl
        ld a,e
        add a,4
        ld e,a
        jp .ch

; strlen: HL = text -> A = length. Keeps HL.
strlen: push hl
        ld b,0
.l:     ld a,(hl)
        or a
        jr z,.e
        inc hl
        inc b
        jr .l
.e:     ld a,b
        pop hl
        ret

; centrebig: HL = text, C = y, D = 1 or 2: the ROM font, centred
centrebig:
        call strlen
        add a,a                 ; 4 bytes a character: column = 40 - 2*len
        neg
        add a,40
        ld e,a
        jp putsbig

; fmtn: HL = number, B = digits, DE = buffer: the digits (leading zeros).
; Keeps DE.
fmtn:   push de
        ld a,e
        add a,b
        ld e,a
        jr nc,.d
        inc d
.d:     dec de
        push bc
        ld c,10
        call div16              ; HL = HL/10, A = remainder (keeps DE)
        pop bc
        add a,'0'
        ld (de),a
        djnz .d
        pop de
        ret

; bcd6: HL = 3 BCD bytes (high first), DE = buffer: 6 digits
bcd6:   ld b,3
.l:     ld a,(hl)
        rrca
        rrca
        rrca
        rrca
        and 15
        add a,'0'
        ld (de),a
        inc de
        ld a,(hl)
        and 15
        add a,'0'
        ld (de),a
        inc de
        inc hl
        djnz .l
        ret
