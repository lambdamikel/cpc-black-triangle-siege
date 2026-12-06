; ------------------------------------------------------------------ keys.asm
KEYS:   ds 10                   ; 1 = pressed
KEYSOLD: ds 10

; readkeys: the 10 matrix rows through the PPI and the PSG's port A
readkeys:
        ld hl,KEYS
        ld de,KEYSOLD
        ld bc,10
        ldir
        di                      ; (the interrupt plays sound on the PSG)
        ld bc,#F40E
        out (c),c
        ld bc,#F6C0
        out (c),c
        xor a
        out (c),a
        ld bc,#F792
        out (c),c
        ld hl,KEYS
        ld a,#40
        ld e,10
.row:   ld b,#F6
        out (c),a
        ld b,#F4
        in d,(c)
        ld (hl),d
        inc hl
        inc a
        dec e
        jr nz,.row
        ld bc,#F782
        out (c),c
        ld bc,#F600
        out (c),c
        ei
        ld hl,KEYS              ; active high
        ld b,10
.cp:    ld a,(hl)
        cpl
        ld (hl),a
        inc hl
        djnz .cp
        ret

; kbit: A = key -> HL = KEYS + row, B = A = mask
kbit:   ld c,a
        and 7
        ld b,a
        ld a,1
        inc b
.s:     dec b
        jr z,.d
        add a,a
        jr .s
.d:     ld b,a
        ld a,c
        rrca
        rrca
        rrca
        and 31
        ld e,a
        ld d,0
        ld hl,KEYS
        add hl,de
        ld a,b
        ret

; kdown: A = key -> NZ if held
kdown:  call kbit
        and (hl)
        ret

; kpress: A = key -> NZ if pressed now and not in the last frame
kpress: call kbit
        and (hl)
        ret z
        ld de,10
        add hl,de
        ld a,b
        and (hl)
        xor b
        ret

