; ------------------------------------------------------------------ sound.asm
; AY-3-8912 effects, run from the interrupt at VSYNC (50 Hz). On the title
; screen the title tune plays instead.
; Each channel plays one effect: a tone sweep and/or noise with a volume
; decay. A new effect takes its channel if the channel is idle or the new
; effect's priority is not lower. Idle, channel C throbs with the march of
; the formation (deeper and slower high up, faster as it comes down), and
; channel B buzzes while a laser fires.
;
; channel state (10 bytes), also the layout of an effect after its channel byte:
;   +0 frames left, +1 tone period (0 = no tone), +3 period step (signed),
;   +5 volume (4.4), +6 volume step down, +7 noise period (0 = none),
;   +8 noise step, +9 priority

SNDCH:  ds 30
mixv:   db #3F
noisev: db 0
chn:    db 0
sndt:   db 0

; psgw: A = register, C = value
psgw:   ld b,#F4
        out (c),a
        ld b,#F6
        ld a,#C0
        out (c),a
        xor a
        out (c),a
        ld b,#F4
        out (c),c
        ld b,#F6
        ld a,#80
        out (c),a
        xor a
        out (c),a
        ret

sound_tick:
        ld a,(gstate)
        or a                    ; GS_TITLE: the tune
        jp z,music_tick
        ld hl,sndt
        inc (hl)
        ld a,#3F                ; all off, port A input (keyboard)
        ld (mixv),a
        xor a
        ld (noisev),a
        ld ix,SNDCH
        ld c,0
.ch:    push bc
        call chtick
        pop bc
        ld de,10
        add ix,de
        inc c
        ld a,c
        cp 3
        jr nz,.ch
        ld a,(noisev)
        or a
        jr z,.nn
        ld c,a
        ld a,6
        call psgw
.nn:    ld a,(mixv)
        ld c,a
        ld a,7
        jp psgw

; chtick: IX = channel state, C = channel
chtick: ld a,c
        ld (chn),a
        ld a,(ix+0)
        or a
        jr nz,.on
        ld a,c
        cp 2
        jp z,hum
        cp 1
        jp z,throb
        ld a,8                  ; idle A: silent
        ld c,0
        jp psgw
.on:    dec (ix+0)
        ld l,(ix+1)
        ld h,(ix+2)
        ld a,h
        or l
        jr z,.nt
        call tone
        ld l,(ix+1)             ; sweep, kept in 1..#FFF
        ld h,(ix+2)
        ld e,(ix+3)
        ld d,(ix+4)
        add hl,de
        bit 7,h
        jr nz,.lo
        ld a,h
        cp #10
        jr c,.ps
        ld hl,#FFF
        jr .ps
.lo:    ld hl,1
.ps:    ld a,h
        or l
        jr nz,.p2
        inc l
.p2:    ld (ix+1),l
        ld (ix+2),h
.nt:    ld a,(ix+7)             ; noise
        or a
        jr z,.nn
        ld (noisev),a
        add a,(ix+8)
        cp 32
        jr c,.n1
        ld a,31
.n1:    or a
        jr nz,.n2
        inc a
.n2:    ld (ix+7),a
        ld a,(chn)
        add a,3
        call bitm
        cpl
        ld hl,mixv
        and (hl)
        ld (hl),a
.nn:    ld a,(ix+5)             ; volume
        rrca
        rrca
        rrca
        rrca
        and 15
        ld c,a
        ld a,(chn)
        add a,8
        call psgw
        ld a,(ix+5)
        sub (ix+6)
        jr nc,.v
        xor a
.v:     ld (ix+5),a
        ret

; tone: HL = period on channel (chn), tone enabled in the mixer
tone:   ld a,(chn)
        add a,a
        push hl
        ld c,l
        call psgw
        pop hl
        ld a,(chn)
        add a,a
        inc a
        ld c,h
        call psgw
        ld a,(chn)
        call bitm
        cpl
        ld hl,mixv
        and (hl)
        ld (hl),a
        ret

; bitm: A = 1 << A
bitm:   ld b,a
        ld a,1
        inc b
.l:     dec b
        ret z
        add a,a
        jr .l

; hum: channel C: the formation's march, a low pulse; the lower the
; formation, the higher and the faster
hum:    ld a,(gstate)
        cp GS_PLAY
        jr nz,.off
        ld a,(nlive)
        or a
        jr z,.off
        ld a,(fy)
        sub FY0
        ld b,a                  ; 0 .. about 90
        srl a                   ; the pulse: every 32 ticks at the top, 9 low down
        srl a
        cp 24
        jr c,.p
        ld a,23
.p:     neg
        add a,32
        ld c,a
        ld a,(sndt)
.m:     sub c
        jr nc,.m
        add a,c
        cp 4                    ; sounding for 4 ticks
        jr nc,.off
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        ex de,hl
        ld hl,#500
        or a
        sbc hl,de
        call tone
        ld c,11
        jr .v
.off:   ld c,0
.v:     ld a,10
        jp psgw

; throb: channel B while a laser fires: a rough buzz
throb:  ld a,(lzon)
        or a
        jr z,.off
        ld a,(sndt)
        and 3
        add a,a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld bc,#1C0
        add hl,bc
        call tone
        ld c,10
        jr .v
.off:   ld c,0
.v:     ld a,9
        jp psgw

; sfx_play: HL = effect (channel, then 10 bytes of channel state). Keeps IX, IY.
sfx_play:
        ld a,(gstate)           ; none on the title screen
        or a
        ret z
        push iy
        ld a,(hl)
        inc hl
        ld c,a
        add a,a
        ld b,a
        add a,a
        add a,a
        add a,b
        ld e,a
        ld d,0
        ld iy,SNDCH
        add iy,de
        ld a,(iy+0)
        or a
        jr z,.go
        push hl
        ld de,9
        add hl,de
        ld a,(hl)
        pop hl
        cp (iy+9)
        jr c,.no
.go:    push iy
        pop de
        ld bc,10
        di
        ldir
        ei
.no:    pop iy
        ret

sfx_shot:
        ld hl,SFXD_SHOT
        jr sfx_play
sfx_ping:
        ld hl,SFXD_PING
        jr sfx_play
sfx_boom:
        ld hl,SFXD_BOOM
        jr sfx_play
sfx_charge:
        ld hl,SFXD_CHARGE
        jr sfx_play
sfx_laser:
        ld hl,SFXD_LASER
        jr sfx_play
sfx_emerge:
        ld hl,SFXD_EMERGE
        jr sfx_play
sfx_gundie:
        ld hl,SFXD_GUNDIE
        jr sfx_play
sfx_wave:
        ld hl,SFXD_WAVE
        jr sfx_play
sfx_over:
        ld hl,SFXD_OVER
        jr sfx_play
sfx_shield:
        ld hl,SFXD_SHIELD
        jr sfx_play
sfx_bomb:
        ld hl,SFXD_BOMB
        jr sfx_play
sfx_tink:
        ld hl,SFXD_TINK
        jr sfx_play

;              ch len period    step      vol  dvol noise dn prio
SFXD_SHOT:   db 0, 10, #40,#00, #10,#00, #F0, #18, 0,    0, 5
SFXD_PING:   db 0, 6,  #50,#00, #F8,#FF, #D0, #20, 0,    0, 4
SFXD_BOOM:   db 1, 40, #00,#08, #10,#00, #F8, #06, 6,    1, 6
SFXD_CHARGE: db 2, 32, #00,#03, #F0,#FF, #A0, #00, 0,    0, 3
SFXD_LASER:  db 2, 24, #80,#00, #04,#00, #F0, #08, 4,    0, 4
SFXD_EMERGE: db 1, 30, #00,#04, #E0,#FF, #A0, #05, 20,   #FF, 2
SFXD_GUNDIE: db 1, 80, #80,#04, #20,#00, #F8, #03, 2,    0, 9
SFXD_WAVE:   db 0, 40, #00,#02, #F4,#FF, #E0, #05, 0,    0, 7
SFXD_OVER:   db 1, 100,#00,#02, #10,#00, #F8, #02, 0,    0, 10
SFXD_SHIELD: db 0, 36, #00,#01, #F9,#FF, #E0, #06, 0,    0, 6
SFXD_TINK:   db 0, 6,  #1C,#00, #01,#00, #D0, #28, 0,    0, 5
SFXD_BOMB:   db 1, 120,#00,#07, #0C,#00, #F8, #02, 1,    1, 10

; ---------------------------------------------------------------- music
; the title tune: A = bass, B = chord arpeggio, C = melody; one row of
; MUSIC per eighth note
MUSTEP  equ 10                  ; ticks per row
mtick:  db 0
mrow:   dw MUSIC
mmel:   dw 0
mvol:   db 0
mbas:   dw 0
mbvol:  db 0
mchord: db 0
marp:   db 0
mtk:    db 0
ARPINT: db 24,27,31, 24,28,31   ; minor, major: root + 2 octaves + 0/3(4)/7

; music_on: the tune from its start, the effects cleared
music_on:
        ld hl,MUSIC
        ld (mrow),hl
        xor a
        ld (mtick),a
        ld (mvol),a
        ld (mbvol),a
        ld (mchord),a
        ld hl,SNDCH
        ld b,30
.c:     ld (hl),a
        inc hl
        djnz .c
        ret

music_tick:
        ld hl,mtk
        inc (hl)
        ld a,(mtick)
        or a
        jr nz,.run
        call mread
        ld a,MUSTEP
.run:   dec a
        ld (mtick),a
        ld a,(mtk)              ; the melody decays to a sustain level, the
        and 1                   ; bass faster
        jr nz,.e1
        ld a,(mvol)
        cp 8
        jr c,.e1
        dec a
        ld (mvol),a
.e1:    ld a,(mbvol)
        cp 6
        jr c,.e2
        dec a
        ld (mbvol),a
.e2:    ld a,(mtk)              ; arpeggio: the next chord tone every 2 ticks
        and 1
        jr nz,.e3
        ld a,(marp)
        inc a
        cp 3
        jr c,.a1
        xor a
.a1:    ld (marp),a
.e3:    ld hl,(mbas)
        xor a
        call mper
        ld a,(mchord)           ; arpeggio note
        and #7F
        ld c,a
        ld a,(mchord)
        rlca
        and 1
        ld b,a
        add a,a
        add a,b                 ; 0 or 3
        ld b,a
        ld a,(marp)
        add a,b
        ld e,a
        ld d,0
        ld hl,ARPINT
        add hl,de
        ld a,(hl)
        add a,c
        call nper
        ld a,1
        call mper
        ld hl,(mmel)
        ld a,2
        call mper
        ld a,(mbvol)
        ld c,a
        ld a,8
        call psgw
        ld a,(mchord)
        or a
        jr z,.v
        ld a,7
.v:     ld c,a
        ld a,9
        call psgw
        ld a,(mvol)
        ld c,a
        ld a,10
        call psgw
        ld a,7
        ld c,#38                ; three tones, no noise
        jp psgw

; mper: period HL on channel A
mper:   add a,a
        push af
        push hl
        ld c,l
        call psgw
        pop hl
        pop af
        inc a
        ld c,h
        jp psgw

; nper: HL = period of note A
nper:   add a,a
        ld l,a
        ld h,0
        ld de,NOTETAB
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret

; mread: the next row
mread:  ld hl,(mrow)
        ld a,(hl)
        cp #FF
        jr nz,.r
        ld hl,MUSIC
        ld a,(hl)
.r:     or a                    ; melody: 0 hold, 1 off
        jr z,.m0
        cp 1
        jr z,.mo
        push hl
        call nper
        ld (mmel),hl
        pop hl
        ld a,13
        ld (mvol),a
        jr .m0
.mo:    xor a
        ld (mvol),a
.m0:    inc hl
        ld a,(hl)               ; bass
        or a
        jr z,.b0
        push hl
        call nper
        ld (mbas),hl
        pop hl
        ld a,12
        ld (mbvol),a
.b0:    inc hl
        ld a,(hl)               ; chord
        or a
        jr z,.c0
        ld (mchord),a
.c0:    inc hl
        ld (mrow),hl
        ret
