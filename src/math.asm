; ------------------------------------------------------------------ math.asm
; mul8s: B*C signed 8-bit -> DE signed 16 (quarter squares:
; a*b = f(a+b) - f(a-b), f(n) = n*n/4, table FT indexed by n+256).
; Changes A, HL. Keeps B, C.
mul8s:  ld a,c
        xor #80
        ld e,a                  ; E = b+128
        ld a,b
        xor #80
        ld d,a                  ; D = a+128
        add a,e                 ; a+b+256, carry = bit 8
        ld l,a
        ld a,hi(FTL)
        adc a,0
        ld h,a
        ld a,d
        ld d,(hl)               ; f(a+b) low
        inc h
        inc h
        sub e                   ; a-b, carry = borrow
        ld e,(hl)               ; f(a+b) high
        ld l,a
        ld a,hi(FTL)+1
        sbc a,0                 ; a-b+256: page FTL+1, or FTL if negative
        ld h,a
        ld a,d
        sub (hl)
        ld d,a
        inc h
        inc h
        ld a,e
        sbc a,(hl)
        ld e,d
        ld d,a
        ret

; mulf: B (signed) * C (0-127) -> A = (B*C) >> 7. Keeps B, C.
mulf:   call mul8s
        sla e
        rl d
        ld a,d
        ret

neghl:  xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret

