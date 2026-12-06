; ------------------------------------------------------------------ tunnel.asm
; The portal in the sky: its mouth, the lines along the tube and the rings
; flowing out of it (RINGS: 16 phases of NRING rectangles, far first), all
; in pen 4 (plane 2). The vanishing point glows when something comes.

tunph:  db 0                    ; the rings' phase, 8.4 (16 phases)
tunglow: db 0                   ; > 0: the far end glows

tunstep:                        ; one game step
        ld hl,tunph
        ld a,(hl)
        add a,3
        ld (hl),a
        ld a,(tunglow)
        or a
        ret z
        dec a
        ld (tunglow),a
        ret

tundraw:
        ld bc,TUNX0*256+TUNY0
        ld de,TUNX1*256+TUNY1
        call addbox
        ld a,2
        call setplane
        ld a,(tunph)            ; RINGS + 20*phase
        rrca
        rrca
        rrca
        rrca
        and 15
        ld l,a
        add a,a
        add a,a
        add a,l                 ; 5*phase
        add a,a
        add a,a                 ; 20*phase
        ld l,a
        ld h,0
        ld de,RINGS
        add hl,de
        ld b,NRING
.ring:  push bc
        push hl
tu_r equ $
        call frect
        pop hl
        ld de,4
        add hl,de
        pop bc
        djnz .ring
        ld bc,TUNMX*256+TUNY0   ; the two upright lines along the tube
        ld e,TUNFY0
        call vline4
        ld bc,TUNMX*256+TUNFY1
        ld e,TUNY1
        call vline4
        ld hl,TLINES            ; the slanting ones
        ld b,8
.ln:    ld a,(hl)               ; (upright: skip)
        inc hl
        inc hl
        cp (hl)
        dec hl
        dec hl
        jr nz,.ln1
        inc hl
        inc hl
        inc hl
        inc hl
        djnz .ln
        jr .ln2
.ln1:   push bc
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld e,(hl)
        inc hl
        push hl
tu_l equ $
        call drawline
        pop hl
        pop bc
        djnz .ln
.ln2:   ld hl,MOUTH
tu_m equ $
        call frect
        ld a,(tunglow)          ; the far end
        or a
        ret z
        and 2
        ld a,7
        jr nz,.g
        ld a,11
.g:     ld bc,(TUNVX-1)*256+TUNVY-1
        call dot
        ld a,7
        ld bc,(TUNVX-1)*256+TUNVY+1
        jp dot
MOUTH:  db TUNX0,TUNX1,TUNY0,TUNY1

; frect: HL = x0, x1, y0, y1: a rectangle in pen 4 (the tunnel is drawn
; first, so its bytes are written, not ORed, except at the ends)
frect:  ld b,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld e,(hl)
        push bc
        push de
        call hline4             ; top
        pop de
        pop bc
        push bc
        push de
        ld c,e
        call hline4             ; bottom
        pop de
        pop bc
        inc c                   ; the sides between
        dec e
        ld a,e
        cp c
        ret c
        push bc
        push de
        call vline4
        pop de
        pop bc
        ld b,d
        jp vline4

; hline4: C = y, B = x0, D = x1 (x0 <= x1)
hline4: ld a,b
        srl a
        ld e,a
        call scraddr
        ld a,d
        srl a
        sub e
        ld c,a                  ; bytes after the first
        ld e,#30                ; first byte: both pixels, or the right one
        bit 0,b
        jr z,.f
        ld e,#10
.f:     ld a,c
        or a
        jr nz,.m
        ld a,#30                ; one byte
        bit 0,d
        jr nz,.o
        ld a,#20
.o:     and e
        or (hl)
        ld (hl),a
        ret
.m:     ld a,e
        or (hl)
        ld (hl),a
        inc hl
        ld a,40                 ; C-1 whole bytes between: into the run
        sub c
        inc a
        add a,a
        ld (.j+1),a
        ld a,#30
.j:     jr $+2
        repeat 40
        ld (hl),a
        inc hl
        rend
        ld a,#30                ; last byte: both, or the left one
        bit 0,d
        jr nz,.o2
        ld a,#20
.o2:    or (hl)
        ld (hl),a
        ret

; vline4: B = x, C = y0, E = y1 (y0 <= y1). The steps from line to line
; are popped from DOWN (interrupts off meanwhile), two lines a turn.
vlsp:   dw 0
vline4: ld a,e
        sub c
        inc a
        ld e,a                  ; rows
        ld a,b
        srl a
        call scraddr
        ld a,c                  ; SP = DOWN + 2*y0
        add a,a
        ld (vlsp),a
        ld a,hi(DOWN)
        adc a,0
        ld (vlsp+1),a
        ld a,#EE                ; set 5,(hl) or set 4,(hl)
        bit 0,b
        jr z,.p
        ld a,#E6
.p:     ld (.s1+1),a
        ld (.s2+1),a
        ld (.s3+1),a
        ld a,e
        srl a
        ld b,a                  ; pairs
        di
        ld (savesp),sp
        ld sp,(vlsp)
        jr nc,.ev
.s1:    set 5,(hl)              ; an odd one first
        pop de
        add hl,de
.ev:    inc b
        dec b
        jr z,.x
.l:
.s2:    set 5,(hl)
        pop de
        add hl,de
.s3:    set 5,(hl)
        pop de
        add hl,de
        djnz .l
.x:     ld sp,(savesp)
        ei
        ret
