; ------------------------------------------------------------------ game.asm
; The game's states, waves, score, panel and messages.

GS_TITLE equ 0
GS_PLAY  equ 1
GS_DEAD  equ 2                  ; the gun was hit: it comes back
GS_OVER  equ 3

gstate: db GS_TITLE
gtimer: db 0
wave:   db 0
wleft:  db 0                    ; enemies still to come out this wave
nlive:  db 0                    ; enemies out
spawnd: db 50                   ; steps between two
wavet:  db 0                    ; > 0: the next wave comes when it runs out
lives:  db 3
score:  db 0,0,0                ; BCD, high first
hiscore: db 0,0,0
hudsc:  db 0                    ; > 0: draw it into the next pages
hudhi:  db 0
hudct:  db 0
hudlv:  db 0
hudsp:  db 0                    ; shields, bombs
msgp:   dw 0
msgt:   db 0                    ; message steps left (255 = stays)
msgpen: db 11
fireup: db 0                    ; fire was let go (on the title screen)
level:  db 1                    ; 0 easy, 1 normal, 2 hard
lvoff:  db 0                    ; the level's head start in waves
dmask:  db 3                    ; the lasers eat the city when (beam & dmask) = 0
lrprev: db 0                    ; the direction keys at the last step
hudlvl: db 0                    ; > 0: draw the level line (title)
LVHEAD: db 0,1,3
LVDMG:  db 3,1,0
LVSH:   db 5,4,3                ; shields a game
LVTSH:  db 2,5,10               ; triangle shields: chance per step, /1024

; ewave: A = the wave plus the level's head start. Keeps BC, DE, HL.
ewave:  push hl
        ld a,(lvoff)
        ld hl,wave
        add a,(hl)
        pop hl
        ret

; step: one game step (1/50 s)
step:   call tunstep
        call debrisstep
        ld a,(msgt)
        or a
        jr z,.m
        inc a
        jr z,.m
        dec a
        dec a
        ld (msgt),a
.m:     ld a,(gstate)
        cp GS_TITLE
        jr nz,.g
        call lvkeys
        call firekey            ; fire (after letting go) starts a game
        jr nz,.f
        ld a,1
        ld (fireup),a
        ret
.f:     ld a,(fireup)
        or a
        ret z
        jp newgame
.g:     call enemystep
st_sh equ $
        call shotstep
st_gn equ $
        call gunstep
        ld a,(gstate)
        cp GS_PLAY
        jr nz,.np
st_sp equ $
        call spawner
st_fi equ $
        call fire
        ld a,(wavet)            ; between waves
        or a
        ret z
        dec a
        ld (wavet),a
        ret nz
        if CAMPAIGN
        ld a,(camp)             ; a campaign's stage ends after CWAVES waves
        or a
        jr z,.nw
        ld a,(wave)
        cp CWAVES
        jp nc,campwon
.nw:
        endif
        jp nextwave
.np:    ld hl,gtimer
        dec (hl)
        ret nz
        cp GS_DEAD
        jp z,respawn
        if CAMPAIGN
        ld a,(camp)             ; a campaign goes on to the verdict
        or a
        jp nz,camplost
        endif
        jp titleinit            ; game over: back to the title

; newgame: a new game from wave 1
newgame:
        call music_off
        xor a
        ld (wave),a
        ld (fireup),a
        ld hl,0
        ld (score),hl
        ld (score+1),hl
        ld a,3
        ld (lives),a
        xor a                   ; no level line any more
        ld (hudlvl),a
        ld a,(level)            ; the level: a head start, the lasers' damage
        ld e,a
        ld d,0
        ld hl,LVHEAD
        add hl,de
        ld a,(hl)
        ld (lvoff),a
        if CAMPAIGN
        ld hl,lvextra           ; beyond HARD: a longer head start
        add a,(hl)
        ld (lvoff),a
        endif
        ld hl,LVDMG
        add hl,de
        ld a,(hl)
        ld (dmask),a
        ld hl,LVSH
        add hl,de
        ld a,(hl)
        ld (shields),a
        ld hl,LVTSH
        add hl,de
        ld a,(hl)
        ld (tshthr),a
        ld a,1                  ; a bomb to start with
        ld (bombs),a
        xor a
        ld (bkills),a
        ld (gshld),a
        ld a,3
        ld (udprev),a
        call clrobjs
        call clrsky
        call cityinit
        call hudlabels
        ld a,72*1
        ld (gx),a
        ld a,1
        ld (galive),a
        xor a
        ld (ginv),a
        ld a,GS_PLAY
        ld (gstate),a
        call hudall
        jp nextwave

; clrobjs: no enemies, shots, debris
clrobjs:
        ld hl,ENEMY
        ld de,ENEMY+1
        ld bc,NSLOT*ESIZE+NSHOT*SSIZE+NDEB*DSIZE-1
        ld (hl),0
        ldir
        ld a,1
        ld (fdirty),a
        xor a
        ld (nlive),a
        ld (nbeam),a
        ld (wleft),a
        ld (wavet),a
        ld (msgt),a
        ret

; nextwave: the formation back at the top, more and faster enemies
nextwave:
        ld hl,wave
        inc (hl)
        ld a,(hl)
        add a,a                 ; 6 + 2*wave of them, at most 20
        add a,6
        cp 21
        jr c,.n
        ld a,20
.n:     ld (wleft),a
        ld a,80
        ld (fx),a
        ld a,FY0
        ld (fy),a
        xor a
        ld (fxl),a
        ld (fyl),a
        ld (fdir),a
        ld (fdrop),a
        call ewave              ; speed 40 + 12*wave (8.8)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld e,l
        ld d,h
        add hl,hl
        add hl,de
        ld de,40
        add hl,de
        ld (fbase),hl
        call ewave              ; 38 - 2*wave steps between them, at least 18
        add a,a
        neg
        add a,38
        cp 18
        jr nc,.s
        ld a,18
.s:     ld (spawnd),a
        ld a,60
        ld (spawnt),a
        call ewave              ; lasers at a time: 1 + wave/2, at most 3
        srl a
        inc a
        cp 4
        jr c,.b
        ld a,3
.b:     ld (maxbeam),a
        ld a,(wave)             ; the wave's colours
        dec a
.w:     cp 6
        jr c,.w2
        sub 6
        jr .w
.w2:    add a,a
        ld e,a
        ld d,0
        ld hl,WCOLS
        add hl,de
        ld a,(hl)
        ld (INKS+1),a
        ld (INKS+5),a
        inc hl
        ld a,(hl)
        ld (INKS+2),a
        ld (INKS+6),a
        di
        call setinks
        ei
        ld a,(wave)             ; "WAVE n"
        ld l,a
        ld h,0
        ld b,2
        ld de,MSG_WAVE+5
        call fmtn
        ld a,(MSG_WAVE+5)
        cp '0'
        jr nz,.m
        ld a,(MSG_WAVE+6)
        ld (MSG_WAVE+5),a
        ld a,' '
        ld (MSG_WAVE+6),a
.m:     ld hl,MSG_WAVE
        ld a,100
        jp message
WCOLS:  db #4A,#4D              ; cubes, tori: yellow, magenta
        db #52,#4F              ; green, pastel magenta
        db #4B,#4E              ; white, orange
        db #43,#57              ; pastel yellow, sky blue
        db #5A,#47              ; lime, pink
        db #4F,#4A              ; pastel magenta, yellow

; trigone: an enemy is gone: the wave is cleared when none are left
trigone:
        ld a,(wleft)
        ld hl,nlive
        or (hl)
        ret nz
        ld a,(gstate)           ; (also while the gun is down: the wave
        cp GS_OVER              ; comes when it is back)
        ret z
        ld a,(citypc)           ; bonus: 10 points for each percent of the city
        ld b,0
.t:     sub 10
        jr c,.t2
        inc b
        jr .t
.t2:    add a,10                ; B = tens, A = units -> BCD of 10*percent
        ld c,a
        ld a,b
        ld hl,#1000
        cp 10
        jr nc,.ad
        ld h,a
        ld a,c
        rlca
        rlca
        rlca
        rlca
        ld l,a
.ad:    call addscore
        ld hl,MSG_CLEAR
        ld a,90
        call message
        call sfx_wave
        ld a,120
        ld (wavet),a
        ret

; addscore: HL = points (BCD, 4 digits)
addscore:
        ld a,(score+2)
        add a,l
        daa
        ld (score+2),a
        ld a,(score+1)
        adc a,h
        daa
        ld (score+1),a
        ld a,(score)
        adc a,0
        daa
        ld (score),a
        ld a,2
        ld (hudsc),a
        ret

; gundead: the gun was hit
gundead:
        ld hl,lives
        dec (hl)
        ld a,2
        ld (hudlv),a
        ld a,GS_DEAD
        ld (gstate),a
        ld a,120
        ld (gtimer),a
        ret

respawn:
        ld a,(lives)
        or a
        ld hl,MSG_OVER
        jp z,gameover
        ld a,1
        ld (galive),a
        ld a,100
        ld (ginv),a
        ld a,GS_PLAY
        ld (gstate),a
        ret

; gameover: HL = the message
gameover:
        ld a,255
        call message
        ld a,GS_OVER
        ld (gstate),a
        ld a,250
        ld (gtimer),a
        xor a
        ld (fireup),a
        call sfx_over
        ld hl,score             ; a new high score?
        ld de,hiscore
        ld b,3
.c:     ld a,(de)
        cp (hl)
        jr c,.new
        ret nz
        inc hl
        inc de
        djnz .c
        ret
.new:   ld hl,score
        ld de,hiscore
        ld bc,3
        ldir
        ld a,2
        ld (hudhi),a
        ret

; message: HL = text, A = steps (255: stays)
message:
        ld (msgp),hl
        ld (msgt),a
        ret

drawmsg:
        ld a,(msgt)
        or a
        ret z
        ld a,(msgpen)
        call settpen
        ld hl,(msgp)
        ld c,92
        ld d,1
        call centrebig
        ld bc,0*256+92
        ld de,159*256+99
        jp addbox

MSG_WAVE:  db "WAVE   ",0
MSG_CLEAR: db "WAVE CLEARED",0
MSG_OVER:  db "GAME OVER",0
MSG_LAND:  db "THE CITY HAS FALLEN",0
MSG_BOMB:  db "MONSTER BOMB READY",0

; ---------------------------------------------------------------- panel
; line 0: SCORE 000000  HI 000000  CITY 100%  ^^^
hudlabels:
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
.one:   ld a,12
        call settpen
        ld hl,.t1
        ld e,0
        ld c,0
        call puts3at
        ld hl,.t2
        ld e,25
        ld c,0
        call puts3at
        ld hl,.t3
        ld e,44
        ld c,0
        jp puts3at
.t1:    db "SCORE",0
.t2:    db "HI",0
.t3:    db "CITY",0

hudall: ld a,2
        ld (hudsp),a
        ld (hudsc),a
        ld (hudhi),a
        ld (hudct),a
        ld (hudlv),a
        ret

hud:    ld a,(hudlvl)
        or a
        call nz,drawlvl
        ld a,(hudsc)
        or a
        jr z,.h
        dec a
        ld (hudsc),a
        ld hl,score
        ld de,hbuf
        call bcd6
        xor a
        ld (de),a
        ld a,11
        call settpen
        ld hl,hbuf
        ld e,11
        ld c,0
        call puts3at
.h:     ld a,(hudhi)
        or a
        jr z,.c
        dec a
        ld (hudhi),a
        ld hl,hiscore
        ld de,hbuf
        call bcd6
        xor a
        ld (de),a
        ld a,11
        call settpen
        ld hl,hbuf
        ld e,30
        ld c,0
        call puts3at
.c:     ld a,(hudct)
        or a
        jr z,.sp
        dec a
        ld (hudct),a
        ld a,(citypc)
        ld l,a
        ld h,0
        ld b,3
        ld de,hbuf
        call fmtn
        ld a,'%'
        ld (hbuf+3),a
        xor a
        ld (hbuf+4),a
        ld a,(hbuf)             ; no leading zeros
        cp '0'
        jr nz,.c1
        ld a,' '
        ld (hbuf),a
        ld a,(hbuf+1)
        cp '0'
        jr nz,.c1
        ld a,' '
        ld (hbuf+1),a
.c1:    ld a,(citypc)
        cp 50
        ld a,11
        jr nc,.c2
        ld a,9                  ; red when half is gone
.c2:    call settpen
        ld hl,hbuf
        ld e,53
        ld c,0
        call puts3at
.sp:    ld a,(hudsp)
        or a
        jr z,.l
        dec a
        ld (hudsp),a
        ld a,(shields)
        ld b,4                  ; cyan
        ld c,'*'
        ld e,63
        call hudicon
        ld a,(bombs)
        ld b,8                  ; orange
        ld c,'@'
        ld e,69
        call hudicon
.l:     ld a,(hudlv)
        or a
        ret z
        dec a
        ld (hudlv),a
        ld hl,hbuf              ; a gun for each life left (the one playing too)
        ld b,3
        ld a,(lives)
        ld c,a
.lv:    ld a,' '
        inc c
        dec c
        jr z,.lv2
        dec c
        ld a,'^'
.lv2:   ld (hl),a
        inc hl
        djnz .lv
        ld (hl),0
        ld a,4
        call settpen
        ld hl,hbuf
        ld e,74
        ld c,0
        jp puts3at
hbuf:   ds 8

; hudicon: A = count, B = pen, C = icon, E = column: icon and digit
hudicon:
        or a
        jr nz,.p
        ld b,12                 ; none left: grey
.p:     add a,'0'
        ld (hbuf+1),a
        ld a,c
        ld (hbuf),a
        xor a
        ld (hbuf+2),a
        ld a,b
        call settpen
        ld hl,hbuf
        ld c,0
        jp puts3at

; lvkeys: on the title screen, left and right choose the level
lvkeys: call lrkeys
        ld hl,lrprev
        ld c,(hl)
        ld (hl),a
        ld b,a
        ld a,c
        cpl
        and b                   ; just pressed
        ret z
        ld hl,level
        rra
        jr nc,.r
        ld a,(hl)
        or a
        ret z
        dec (hl)
        jr .d
.r:     ld a,(hl)
        cp 2
        ret nc
        inc (hl)
.d:     ld a,2
        ld (hudlvl),a
        ret

; drawlvl: A = hudlvl: the title's level line into this page
LVCOL   equ 13
LVY     equ 115
drawlvl:
        dec a
        ld (hudlvl),a
        ld a,12
        call settpen
        ld hl,T_LEVEL
        ld e,LVCOL
        ld c,LVY
        call puts3at
        ld iy,LVTAB
        ld b,0
.n:     push bc
        ld a,(level)
        cp b
        ld a,12                 ; the others dim
        ld l,(iy+1)
        ld h,(iy+2)
        jr nz,.p
        ld a,11                 ; the chosen one bright, in <>
        ld l,(iy+3)
        ld h,(iy+4)
.p:     push hl
        call settpen
        pop hl
        ld e,(iy+0)
        ld c,LVY
        call puts3at
        ld de,5
        add iy,de
        pop bc
        inc b
        ld a,b
        cp 3
        jr nz,.n
        ret
LVTAB:  db LVCOL+14
        dw T_L0,T_L0S
        db LVCOL+26
        dw T_L1,T_L1S
        db LVCOL+42
        dw T_L2,T_L2S
T_LEVEL: db "LEVEL:",0
T_L0:   db " EASY ",0
T_L0S:  db "<EASY>",0
T_L1:   db " NORMAL ",0
T_L1S:  db "<NORMAL>",0
T_L2:   db " HARD ",0
T_L2S:  db "<HARD>",0
