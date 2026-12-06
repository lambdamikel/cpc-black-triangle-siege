; ------------------------------------------------------------------ title.asm
; The title screen: the tunnel turning over the city, the tune.

titleinit:
        ld a,GS_TITLE
        ld (gstate),a
        xor a
        ld (galive),a
        ld (fireup),a
        call clrobjs
        call clrsky
        call cityinit
        ld a,2
        ld (hudlvl),a           ; the level line, in the next two pages
        ld a,3
        ld (lrprev),a           ; keys held now do not count
        call hudlabels
        call hudall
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
        call setpage
        jp music_on
.one:   ld a,7
        call settpen
        ld hl,T_BLACK
        ld c,66
        ld d,1
        call centrebig
        ld a,9
        call settpen
        ld hl,T_SIEGE
        ld c,78
        ld d,2
        call centrebig
        ld a,11
        call settpen
        ld hl,T_FIRE
        ld c,104
        ld d,1
        call centrebig
        ld a,12
        call settpen
        ld hl,T_MOVE
        ld e,10
        ld c,125
        call puts3at
        ld hl,T_SHOOT
        ld e,10
        ld c,134
        call puts3at
        ld hl,T_UPDN
        ld e,10
        ld c,143
        call puts3at
        ld a,4
        call settpen
        ld hl,T_CRED
        ld e,11
        ld c,152
        jp puts3at

T_BLACK: db "BLACK TRIANGLE",0
T_SIEGE: db "SIEGE",0
T_FIRE:  db "PRESS FIRE",0
T_MOVE:  db "MOVE:  CURSOR KEYS OR JOYSTICK",0
T_SHOOT: db "FIRE:  SPACE, COPY OR FIRE",0
T_UPDN:  db "UP: SHIELD  DOWN: MONSTER BOMB",0
T_CRED:  db "(C) 2026 CLAUDE & LAMBDAMIKEL",0

music_off:
        ret
