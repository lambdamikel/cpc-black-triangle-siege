; ------------------------------------------------------------------ objects.asm
; The enemies (one per formation slot), the formation, the lasers, the
; player's shots, the debris and the gun.
;
; Slot i: column i&3, row i>>2; its place is (fx + 30*col - 45, fy + 36*row).
; An enemy comes out of the tunnel (state 1, growing from the far end to the
; mouth), flies to its slot (state 2) and then keeps it (state 3). Only the
; lowest enemy of a column fires: it charges (its lights turn red), then
; holds a laser on the city below for a while. The laser kills the gun if
; it touches it, and eats into the buildings.

NSLOT   equ 8
ESIZE   equ 16
E_ST    equ 0                   ; 0 empty, 1 coming out, 2 joining, 3 in formation
E_TY    equ 1                   ; 0 triangle, 1 cube, 2 torus
E_XL    equ 2                   ; x, 8.8 (the middle)
E_X     equ 3
E_YL    equ 4                   ; y, 8.8
E_Y     equ 5
E_SC    equ 6                   ; scale, 127 = full size
E_PH    equ 7                   ; wobble/spin phase (32 steps: bits 7-3)
E_PV    equ 8                   ; phase speed
E_HP    equ 9
E_FL    equ 10                  ; flash after a hit
E_T     equ 11                  ; coming out: progress; in formation: fire countdown
E_CH    equ 12                  ; charging
E_BM    equ 13                  ; firing
E_BY    equ 14                  ; the laser's lower end (line)
E_BX    equ 15                  ; the laser's byte column

NSHOT   equ 2
SSIZE   equ 4                   ; active, x, y, -
NDEB    equ 32
DSIZE   equ 10                  ; life, x 8.8, y 8.8, vx, vy, dx, dy, -

FY0     equ 42                  ; the formation's first row at the start
ROWDY   equ 36
COLDX   equ 28
GUNY    equ 147                 ; the gun's top line
LANDY   equ GUNY-18             ; an enemy this low has landed
CHARGET equ 32                  ; ticks of charging
BEAMT   equ 44                  ; ticks of firing

fxl:    db 0                    ; the formation: x of its middle, 8.8
fx:     db 80
fyl:    db 0                    ; y of its first row, 8.8
fy:     db FY0
fdir:   db 0                    ; 0 right, 1 left
fdrop:  db 0                    ; lines still to drop
fbase:  dw 0                    ; speed at the top (8.8 per step), per wave
nbeam:  db 0                    ; lasers firing or charging
maxbeam: db 1

gdir:   db 0                    ; the keys held this step
gxl:    db 0                    ; the gun: left pixel, 8.8
gx:     db 72
galive: db 1
ginv:   db 0                    ; invulnerable (blinking) after coming back
gcool:  db 0                    ; shot cooldown
gshld:  db 0                    ; the shield: steps left
shields: db 0                   ; shields left this game
bombs:  db 0                    ; monster bombs held
bkills: db 0                    ; enemies shot towards the next bomb
udnow:  db 0                    ; up/down held
udprev: db 0                    ; up/down at the last step
flasht: db 0                    ; the bomb's flash: frames left (interrupt)
SHT     equ 150                 ; steps a shield lasts
BOMBK   equ 12                  ; enemies shot for a bomb
MAXBOMB equ 3
tshthr: db 3                    ; triangle shields: chance per step, /1024
TSHIM   equ 9                   ; E_FL from this up: shielded (below: hit flash)
TSHMIN  equ 50                  ; a shield lasts 50-113 steps

; xrnd: 16-bit xorshift -> A, HL. Keeps BC, DE.
xrnd:   ld hl,#2A17
        ld a,h
        rra
        ld a,l
        rra
        xor h
        ld h,a
        ld a,l
        rra
        ld a,h
        rra
        xor l
        ld l,a
        xor h
        ld h,a
        ld (xrnd+1),hl
        ret

; slotxy: A = slot -> D = x, E = y of its place. Keeps BC, IX, IY.
slotxy: push af
        and 3
        add a,a                 ; 28*col
        add a,a
        ld e,a
        add a,a
        add a,a
        add a,a
        sub e
        ld e,a
        ld a,(fx)
        add a,e
        sub 42
        cp 200                  ; kept on the screen (a new column may lie
        jr c,.c1                ; beyond its edge for a moment)
        xor a
.c1:    cp 18
        jr nc,.c2
        ld a,18
.c2:    cp 143
        jr c,.c3
        ld a,142
.c3:    ld d,a
        pop af
        and 4
        ld a,(fy)
        jr z,.r0
        add a,ROWDY
.r0:    ld e,a
        ret

; eaddr: A = slot -> IX = its enemy. Keeps BC, DE, HL? (uses DE)
eaddr:  push de
        add a,a
        add a,a
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld ix,ENEMY
        add ix,de
        pop de
        ret

; ---------------------------------------------------------------- the step
; enemystep: one game step of all enemies and the formation
lzon:   db 0                    ; lasers firing
enemystep:
        xor a
        ld (lzon),a
        call formstep
        ld b,0
.e:     push bc
        ld a,b
        call eaddr
        ld a,(ix+E_ST)
        or a
        call nz,onestep
        pop bc
        inc b
        ld a,b
        cp NSLOT
        jr nz,.e
        ret

; tshield: IX = enemy in formation: now and then a triangle shields itself
; for 1-2 s (E_FL >= TSHIM: shots bounce off). Keeps B.
tshield:
        ld a,(ix+E_TY)
        or a
        ret nz
        ld a,(ix+E_FL)          ; not while flashing or shielded
        or a
        ret nz
        ld a,(ix+E_BM)          ; nor while its laser is on
        or (ix+E_CH)
        ret nz
        call xrnd
        ld e,l
        ld c,a
        ld a,h
        and 3
        ret nz
        ld a,(tshthr)           ; c < tshthr
        cp c
        ret c
        ret z
        ld a,e
        and 63
        add a,TSHMIN
        ld (ix+E_FL),a
        ret

; onestep: IX = enemy, B = slot
onestep:
        ld a,(ix+E_PH)
        add a,(ix+E_PV)
        ld (ix+E_PH),a
        ld a,(ix+E_FL)
        or a
        jr z,.nf
        dec (ix+E_FL)
.nf:    ld a,(ix+E_ST)
        cp 1
        jr z,.out
        cp 2
        jr z,.join
        ld a,b                  ; in formation: keep the place
        call slotxy
        ld (ix+E_X),d
        ld (ix+E_Y),e
        xor a
        ld (ix+E_XL),a
        ld (ix+E_YL),a
        ld a,e                  ; landed?
        cp LANDY
        jp nc,landed
        call tshield
        jp efire
.out:   ld a,(ix+E_T)           ; coming out of the tunnel
        inc a
        cp EMN
        jr nc,.o2
        ld (ix+E_T),a
        ld e,a
        ld d,0
        ld hl,EMS
        add hl,de
        ld a,(hl)
        ld (ix+E_SC),a
        ld hl,EMY
        add hl,de
        ld a,(hl)
        ld (ix+E_Y),a
        ret
.o2:    ld (ix+E_ST),2
        ld a,1
        ld (fdirty),a
        ld (ix+E_SC),127
        ret
.join:  ld a,b                  ; flying to the place: 1/8 of the way a step
        call slotxy
        ld a,d
        ld c,(ix+E_XL)
        ld b,(ix+E_X)
        call .ap
        ld (ix+E_XL),c
        ld (ix+E_X),b
        ld h,a
        ld a,e
        ld c,(ix+E_YL)
        ld b,(ix+E_Y)
        call .ap
        ld (ix+E_YL),c
        ld (ix+E_Y),b
        or h
        ret nz
        ld (ix+E_ST),3          ; there
        call xrnd
        and 63
        add a,60
        ld (ix+E_T),a
        ret
; .ap: A = target, BC = position 8.8 -> BC moved, A = 0 if it arrived
.ap:    sub b
        jr z,.a0
        push hl
        ld l,a                  ; (target - pos) * 32 (8.8 / 8)
        sbc a,a                 ; sign (carry from sub)
        ld h,a
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h                  ; at least 1/2 pixel a step
        or a
        jr nz,.a1
        ld a,l
        cp #80
        jr nc,.a1
        ld l,#80
.a1:    bit 7,h
        jr z,.a2
        ld a,h
        inc a
        jr nz,.a2
        ld a,l
        cp #81
        jr c,.a2
        ld l,#80
.a2:    ld a,c
        add a,l
        ld c,a
        ld a,b
        adc a,h
        ld b,a
        pop hl
        ld a,1
        ret
.a0:    ld c,0
        ret

; formstep: the formation marches; at a side it drops and turns
formstep:
        ld a,(fdrop)
        or a
        jr z,.m
        dec a
        ld (fdrop),a
        ld hl,fy
        inc (hl)
        ret
.m:     ld a,(fy)               ; speed = base + (fy-FY0)*2/256 + missing*6/256
        sub FY0
        ld l,a
        ld h,0
        add hl,hl
        ld de,(fbase)
        add hl,de
        ld a,(nlive)
        cpl
        add a,9                 ; 8 - live
        jr nc,.ml
        ld e,a
        add a,a
        add a,e
        add a,a
        ld e,a
        ld d,0
        add hl,de
.ml:    ex de,hl
        ld hl,(fxl)
        ld a,(fdir)
        or a
        jr nz,.lf
        add hl,de
        jr .mv
.lf:    or a
        sbc hl,de
.mv:    ld (fxl),hl
        call fedgesc            ; turn at the sides
        ret z
        ld a,(fdir)
        or a
        jr nz,.gl
        ld a,(fx)               ; going right: the rightmost enemy's right side
        add a,c                 ; fx + 28*col - 42 + 14 > 156?
        cp 185
        ret c
        ld a,1
        jr .turn
.gl:    ld a,(fx)               ; going left: fx + 28*col - 42 - 14 < 3?
        add a,b
        cp 59
        ret nc
        xor a
.turn:  ld (fdir),a
        ld a,3
        ld (fdrop),a
        ret

; fedgesc: fedges, recomputed only when an enemy joined or left
fdirty: db 1
fe_bc:  dw 0
fe_z:   db 0
fedgesc:
        ld a,(fdirty)
        or a
        jr z,.c
        xor a
        ld (fdirty),a
        push ix
        call fedges
        pop ix
        ld (fe_bc),bc
        ld a,0
        jr z,.z
        inc a
.z:     ld (fe_z),a
.c:     ld bc,(fe_bc)
        ld a,(fe_z)
        or a
        ret

; fedges: B = 28*leftmost column, C = 28*rightmost column of the enemies
; that keep or fly to a place; Z if there are none
fedges: ld b,#FF
        ld c,0
        ld d,0
        ld e,0
        ld ix,ENEMY
.l:     ld a,(ix+E_ST)
        cp 2
        jr c,.n
        ld d,1
        ld a,e
        and 3
        cp b
        jr nc,.n1
        ld b,a
.n1:    cp c
        jr c,.n
        ld c,a
.n:     push de
        ld de,ESIZE
        add ix,de
        pop de
        inc e
        ld a,e
        cp NSLOT
        jr nz,.l
        ld a,d
        or a
        ret z
        ld a,b
        call .m30
        ld b,a
        ld a,c
        call .m30
        ld c,a
        or 1
        ret
.m30:   add a,a                 ; *28
        add a,a
        ld e,a
        add a,a
        add a,a
        add a,a
        sub e
        ret

; efire: IX = enemy in formation, B = slot: the lowest of its column fires
efire:  ld a,(ix+E_BM)
        or a
        jr nz,.firing
        ld a,(ix+E_CH)
        or a
        jr nz,.charging
        ld a,b                  ; something below it?
        cp 4
        jr nc,.low
        add a,4
        push ix
        call eaddr
        ld a,(ix+E_ST)
        pop ix
        or a
        ret nz
.low:   ld a,(gstate)
        cp GS_PLAY
        ret nz
        dec (ix+E_T)
        ret nz
        ld a,(nbeam)
        ld hl,maxbeam
        cp (hl)
        jr c,.ch
        ld (ix+E_T),20          ; too many: later
        ret
.ch:    inc a
        ld (nbeam),a
        ld (ix+E_CH),CHARGET
        jp sfx_charge
.charging:
        dec (ix+E_CH)
        ret nz
        ld (ix+E_BM),BEAMT
        call sfx_laser
.firing:
        ld hl,lzon
        inc (hl)
        call beamaim
        dec (ix+E_BM)
        jr z,.end
        ld a,(dmask)            ; eat into the city every 4, 2 or 1 steps
        and (ix+E_BM)           ; (the level)
        ret nz
        ld a,(beamgun)
        or a
        jr z,.cty
        dec a
        jp z,gunhit
        ret                     ; stopped above the city
.cty:   ld a,(ix+E_BX)          ; the 4 pixels of the laser
        add a,a
        ld b,a
        ld c,4
.cv:    push bc
        call carve
        pop bc
        inc b
        dec c
        jr nz,.cv
        ld a,(ix+E_BM)          ; the crater widens: its edges every 8 steps
        and 7
        ret nz
        push bc                 ; B = x + 4
        call carve
        pop bc
        ld a,b
        sub 5
        ld b,a
        jp carve
.end:   ld hl,nbeam
        dec (hl)
        call ewave              ; the next shot: 120 - 6*wave + 0-63 steps
        add a,a
        ld b,a
        add a,a
        add a,b
        neg
        add a,120
        cp 40
        jr nc,.t
        ld a,40
.t:     ld b,a
        call xrnd
        and 63
        add a,b
        ld (ix+E_T),a
        ret

; beamaim: IX = firing enemy: E_BX = byte column, E_BY = lower end (the
; gun's top if the gun is under it, else just above the city); beamgun
beamgun: db 0
beamaim:
        xor a
        ld (beamgun),a
        ld a,(ix+E_X)
        sub 2
        jr nc,.x
        xor a
.x:     cp 156
        jr c,.x2
        ld a,156
.x2:    srl a
        ld (ix+E_BX),a
        add a,a                 ; the lowest point of the city under it
        ld e,a
        ld d,0
        ld hl,HMAP
        add hl,de
        ld a,(hl)
        inc hl
        cp (hl)
        jr c,.h1
        ld a,(hl)
.h1:    inc hl
        cp (hl)
        jr c,.h2
        ld a,(hl)
.h2:    inc hl
        cp (hl)
        jr c,.h3
        ld a,(hl)
.h3:    dec a
        ld (ix+E_BY),a
        ld a,(galive)           ; the gun under it?
        or a
        ret z
        ld a,(gshld)            ; the shield over it?
        or a
        jr z,.ns
        ld a,(ix+E_BX)          ; the laser's middle, from the dome's left
        add a,a
        add a,2
        ld hl,gx
        sub (hl)
        add a,SHOFS
        cp SHWID
        ret nc
        ld e,a
        ld d,0
        ld hl,SHTOP
        add hl,de
        ld b,(hl)
        ld a,(ix+E_Y)           ; (not above where it starts)
        add a,13
        cp b
        jr c,.st
        ld b,a
.st:    ld (ix+E_BY),b
        ld a,2                  ; stopped: no harm done
        ld (beamgun),a
        ret
.ns:    ld a,(gx)               ; gun pixels gx+1 .. gx+14, laser 2*BX .. 2*BX+3
        inc a
        ld b,a
        ld a,(ix+E_BX)
        add a,a
        add a,3
        cp b
        ret c
        ld a,b
        add a,13
        ld b,a
        ld a,(ix+E_BX)
        add a,a
        cp b
        jr z,.g
        ret nc
.g:     ld (ix+E_BY),GUNY-1
        ld a,(ginv)
        or a
        ld a,2                  ; blinking: stopped, no harm done
        jr nz,.g2
        ld a,1                  ; the gun is hit
.g2:    ld (beamgun),a
        ret

; landed: an enemy reached the gun's height, or the city is gone: it is lost
landed: ld a,(gstate)           ; (also while the gun is down)
        cp GS_PLAY
        jr z,.l
        cp GS_DEAD
        ret nz
.l:     ld hl,MSG_LAND
        jp gameover

; ---------------------------------------------------------------- spawning
; spawner: one step: a new enemy comes out of the tunnel now and then
spawnt: db 0
spawner:
        ld a,(gstate)
        cp GS_PLAY
        ret nz
        ld hl,spawnt
        ld a,(hl)
        or a
        jr z,.go
        dec (hl)
        ret
.go:    ld a,(wleft)
        or a
        ret z
        ld b,0                  ; one at a time through the tunnel
        ld ix,ENEMY
        ld de,ESIZE
.c:     ld a,(ix+E_ST)
        cp 1
        ret z
        add ix,de
        inc b
        ld a,b
        cp NSLOT
        jr nz,.c
        call xrnd               ; a free slot, from a random start
        and 7
        ld c,8
.f:     push af
        call eaddr
        ld a,(ix+E_ST)
        or a
        jr z,.got
        pop af
        inc a
        and 7
        dec c
        jr nz,.f
        ret
.got:   pop af
        ld hl,wleft
        dec (hl)
        ld hl,nlive
        inc (hl)
        ld (ix+E_ST),1
        ld (ix+E_XL),0
        ld (ix+E_X),TUNVX
        ld (ix+E_YL),0
        ld (ix+E_Y),TUNVY
        ld (ix+E_T),0
        ld (ix+E_SC),20
        ld (ix+E_FL),0
        ld (ix+E_CH),0
        ld (ix+E_BM),0
        call xrnd               ; the type: triangles get likelier each wave
        and 15
        ld b,a
        call ewave
        add a,2
        cp b
        ld a,0
        jr nc,.ty
        bit 0,b
        ld a,1
        jr z,.ty
        inc a
.ty:    ld (ix+E_TY),a
        ld e,a
        ld d,0
        ld hl,HPS
        add hl,de
        ld a,(hl)
        ld (ix+E_HP),a
        ld hl,PVS
        add hl,de
        ld a,(hl)
        ld (ix+E_PV),a
        call xrnd
        ld (ix+E_PH),a
        ld a,30
        ld (tunglow),a
        ld a,(spawnd)
        ld (spawnt),a
        jp sfx_emerge
HPS:    db 2,1,1                ; hits: triangle, cube, torus
PVS:    db 5,7,6                ; phase speed

; ---------------------------------------------------------------- drawing
; drawenemies: the cubes and tori first, the triangles over them
drawenemies:
        ld c,1
        call .pass
        ld c,0
.pass:  ld b,0
.e:     push bc
        ld a,b
        call eaddr
        ld a,(ix+E_ST)
        or a
        jr z,.n
        ld a,(ix+E_TY)
        or a
        jr z,.t
        ld a,c                  ; wire objects in pass 1
        or a
        call nz,drawwire
        jr .n
.t:     ld a,c
        or a
        call z,drawtri
.n:     pop bc
        inc b
        ld a,b
        cp NSLOT
        jr nz,.e
        ret

; project: IX = enemy, HL = its vertices for this step, B = count -> VBUF
project:
        ld a,(ix+E_X)
        ld (.cx+1),a
        ld (.sx+1),a
        ld a,(ix+E_Y)
        ld (.cy+1),a
        ld (.sy+1),a
        ld de,VBUF
        ld a,(ix+E_SC)
        cp 127
        jr c,.scl
.f:     ld a,(hl)
        inc hl
.cx:    add a,0
        ld (de),a
        inc de
        ld a,(hl)
        inc hl
.cy:    add a,0
        ld (de),a
        inc de
        djnz .f
        ret
.scl:   ld c,a                  ; scaled: v*sc/128
.s:     push bc
        push de
        ld b,(hl)
        inc hl
        push hl
        call mulf
        pop hl
.sx:    add a,0
        pop de
        ld (de),a
        inc de
        push de
        ld b,(hl)
        inc hl
        push hl
        call mulf
        pop hl
.sy:    add a,0
        pop de
        ld (de),a
        inc de
        pop bc
        djnz .s
        ret

; ebox: IX = enemy, B = half width, C = half height (full size): its box
ebox:   ld a,(ix+E_SC)
        cp 127
        jr nc,.f
        push bc                 ; scaled: (h*sc)/128 + 1
        ld c,a
        call mulf
        inc a
        pop bc
        push af
        ld b,c
        ld c,(ix+E_SC)
        call mulf
        inc a
        ld c,a
        pop af
        ld b,a
.f:     ld a,(ix+E_X)
        sub b
        sub 2
        ld h,a                  ; x0
        ld a,(ix+E_X)
        add a,b
        add a,2
        ld d,a                  ; x1
        ld a,(ix+E_Y)
        sub c
        sub 2
        ld l,a                  ; y0
        ld a,(ix+E_Y)
        add a,c
        add a,2
        ld e,a                  ; y1
        ld b,h
        ld c,l
        jp addbox

; vbox: B = vertices in VBUF: their box, 1 pixel more all round. Keeps IX.
vbox:   ld hl,VBUF
        ld c,255                ; min x
        ld d,0                  ; max x
        ld e,255                ; min y
        ld iyl,0                ; max y
.l:     ld a,(hl)
        inc l
        cp c
        jr nc,.v1
        ld c,a
.v1:     cp d
        jr c,.v2
        ld d,a
.v2:     ld a,(hl)
        inc l
        cp e
        jr nc,.v3
        ld e,a
.v3:     cp iyl
        jr c,.v4
        ld iyl,a
.v4:     djnz .l
        dec c
        ld b,c
        inc d
        ld c,e
        dec c
        ld a,iyl
        inc a
        ld e,a
        jp addbox

; vstep: IX = enemy, HL = vertex table, A = bytes per step -> HL = this step
vstep:  ld e,a
        ld a,(ix+E_PH)
        rrca
        rrca
        rrca
        and 31
        ld b,a
        ld d,0
        or a
        ret z
.l:     add hl,de
        djnz .l
        ret

; drawwire: IX = a cube or torus
drawwire:
        ld a,(ix+E_TY)
        cp 1
        jr nz,.tor
        ld hl,CUBE_V
        ld a,2*CUBE_NV
ow_v equ $
        call vstep
        ld b,CUBE_NV
ow_p equ $
        call project
        ld b,CUBE_NV
ow_b equ $
        call vbox
        ld a,(ix+E_PH)          ; the edges seen at this step
        rrca
        rrca
        rrca
        and 31
        add a,a
        ld l,a
        ld h,0
        ld de,CUBE_FE
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld b,(hl)
        inc hl
        ld a,0
        jr .draw
.tor:   ld hl,TOR_V
        ld a,2*TOR_NV
        call vstep
        ld b,TOR_NV
        call project
        ld b,TOR_NV
        call vbox
        ld hl,TOR_E
        ld b,TOR_NE
        ld a,1
.draw:  ld c,a                  ; the plane: flashing or charging -> 3 (orange)
        ld a,(ix+E_FL)
        or a
        jr nz,.p3
        ld a,(ix+E_CH)
        and 2
        jr z,.pl
.p3:    ld c,3
.pl:    ld a,c
        push hl
        push bc
ow_s equ $
        call setplane
        pop bc
        pop hl
; edges: HL = edge list (vertex offsets), B = count: lines between VBUF
; points (VBUF is page-aligned)
edges:  ld (eptr),hl
        ld a,b
        ld (ecnt),a
.l:     ld hl,(eptr)
        ld a,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld (eptr),hl
        ld h,hi(VBUF)
        ld l,a
        ld b,(hl)
        inc l
        ld c,(hl)
        ld l,e
        ld d,(hl)
        inc l
        ld e,(hl)
ow_e equ $
        call drawline
        ld hl,ecnt
        dec (hl)
        jr nz,.l
        ret
eptr:   dw 0
ecnt:   db 0

; vclamp: the triangle's 3 vertices in VBUF onto the screen: x 0-159
; (200 and over count as negative), y 8-199 (228 and over: negative)
vclamp: ld hl,VBUF
        ld b,3
.l:     ld a,(hl)
        cp 160
        jr c,.x
        cp 200
        ld a,159
        jr c,.x
        xor a
.x:     ld (hl),a
        inc l
        ld a,(hl)
        cp 200
        jr c,.y
        cp 228
        ld a,199
        jr c,.y
        ld a,8
.y:     ld (hl),a
        inc l
        djnz .l
        ret

; drawtri: IX = a triangle: black, three lights at its corners and one in
; the middle
drawtri:
        ld hl,TRI_V
        ld a,2*TRI_NV
ot_v equ $
        call vstep
        ld b,TRI_NV
ot_p equ $
        call project
        ld b,TRI_NV
ot_b equ $
        call vbox
        ld a,(ix+E_FL)
        or a
        ld a,3                  ; black
        jr z,.k
        ld a,(ix+E_FL)
        cp TSHIM
        ld a,7                  ; white when hit (and as its shield goes)
        jr c,.k
        ld a,(inkt)             ; shielded: cyan, glinting white
        and 12
        ld a,7
        jr z,.k
        ld a,4
.k:     ld e,a
        ld d,0
        ld hl,PENB
        add hl,de
        ld a,(hl)
        ld (hpb),a
        call vclamp
        ld hl,VBUF              ; keep the corners for the lights
        ld de,VBUF+6
        ld bc,6
        ldir
ot_f equ $
        call trifill
ot_l equ $
        ld a,7                  ; lights: white, red while charging
        ld b,(ix+E_CH)
        inc b
        dec b
        jr z,.lc
        ld a,9
.lc:    ld (.lp+1),a
        ld hl,VBUF+6
        ld b,3
.li:    push bc
        ld a,(hl)               ; a quarter of the way in: ((v+c)/2 + v)/2
        ld e,a
        add a,(ix+E_X)
        rra
        add a,e
        rra
        ld b,a
        inc hl
        ld a,(hl)
        ld e,a
        add a,(ix+E_Y)
        rra
        add a,e
        rra
        ld c,a
        inc hl
        push hl
        dec b                   ; the light's 2 pixels about x
.lp:    ld a,7
        call dot
        pop hl
        pop bc
        djnz .li
        ld a,(inkt)             ; the middle light blinks
        and 8
        ret z
        ld b,(ix+E_X)
        ld c,(ix+E_Y)
        ld a,9
        jp dot

; drawbeams: the lasers
drawbeams:
        ld b,0
.e:     push bc
        ld a,b
        call eaddr
        ld a,(ix+E_ST)
        cp 3
        jr nz,.n
        ld a,(ix+E_BM)
        or a
        jr z,.n
        ld a,(ix+E_Y)           ; from under the enemy
        add a,12
        ld c,a
        ld e,(ix+E_BY)
        ld b,(ix+E_BX)
        push bc
        push de
        call vbeam
        pop de
        pop bc
        ld d,b
        inc d
        call addbox2
        ld a,(ix+E_BY)          ; the flare where it hits
        sub 2
        ld c,a
        ld b,(ix+E_BX)
        sla b
        ld a,(inkt)
        and 1
        ld a,7
        jr z,.fl
        ld a,11
.fl:    call dot
.n:     pop bc
        inc b
        ld a,b
        cp NSLOT
        jr nz,.e
        ret

; ---------------------------------------------------------------- shots
shotstep:
        ld a,(gcool)
        or a
        jr z,.c
        dec a
        ld (gcool),a
.c:     ld ix,SHOTS
        ld b,NSHOT
.l:     push bc
        ld a,(ix+0)
        or a
        jr z,.n
        ld a,(ix+2)
        sub 4
        cp 10
        jr nc,.m
        ld (ix+0),0
        jr .n
.m:     ld (ix+2),a
        call shothit
.n:     ld de,SSIZE
        add ix,de
        pop bc
        djnz .l
        ret

drawshots:
        ld ix,SHOTS
        ld b,NSHOT
.l:     push bc
        ld a,(ix+0)
        or a
        jr z,.n
        ld a,(ix+1)
        srl a
        ld c,(ix+2)
        call scraddr
        ld a,(PENB+7)
        ld (hl),a
        NEXTLINE
        ld a,(PENB+7)
        ld (hl),a
        ld b,4
.r:     NEXTLINE
        ld a,(PENB+11)
        ld (hl),a
        djnz .r
        ld b,(ix+1)
        ld d,b
        ld c,(ix+2)
        ld a,c
        add a,5
        ld e,a
        call addbox
.n:     ld de,SSIZE
        add ix,de
        pop bc
        djnz .l
        ret

; fire: a new shot if fire is held, one is free and the gun has cooled
fire:   ld a,(galive)
        or a
        ret z
        ld a,(gcool)
        or a
        ret nz
        call firekey
        ret z
        ld ix,SHOTS
        ld b,NSHOT
.l:     ld a,(ix+0)
        or a
        jr z,.f
        ld de,SSIZE
        add ix,de
        djnz .l
        ret
.f:     ld (ix+0),1
        ld a,(gx)
        add a,7
        ld (ix+1),a
        ld (ix+2),GUNY-4
        ld a,14
        ld (gcool),a
        jp sfx_shot

firekey:
        ld a,47                 ; SPACE
        call kdown
        ret nz
        ld a,9                  ; COPY
        call kdown
        ret nz
        ld a,76                 ; joystick fire 2
        call kdown
        ret nz
        ld a,77                 ; fire 1
        jp kdown

; shothit: IX = shot: does it hit an enemy?
shothit:
        ld iy,ENEMY
        ld b,NSLOT
.l:     push bc
        ld a,(iy+E_ST)
        or a                    ; empty
        jr z,.n
        cp 3                    ; in formation: in reach
        jr nc,.ok
        cp 1                    ; coming out of the tunnel: out of reach
        jr z,.n
        ld a,(iy+E_X)           ; on its way to its place: out of reach while
        cp TUNX0                ; still inside the tunnel's mouth
        jr c,.ok
        cp TUNX1+1
        jr nc,.ok
        ld a,(iy+E_Y)
        cp TUNY1+1
        jr c,.n
.ok:    ld a,(iy+E_TY)          ; half sizes
        ld c,TRI_HW-2
        ld e,TRI_HH-3
        or a
        jr z,.s
        ld c,CUBE_HW
        ld e,CUBE_HH-2
.s:     ld a,(iy+E_SC)
        cp 127
        jr nc,.full
        srl c                   ; small ones: half (coming out)
        srl e
.full:  ld a,(ix+1)             ; |sx - ex| <= hw
        sub (iy+E_X)
        jr nc,.p
        neg
.p:     cp c
        jr z,.x
        jr nc,.n
.x:     ld a,(ix+2)             ; |sy - ey| <= hh
        sub (iy+E_Y)
        jr nc,.q
        neg
.q:     cp e
        jr z,.hit
        jr c,.hit
.n:     ld de,ESIZE
        add iy,de
        pop bc
        djnz .l
        ret
.hit:   pop bc
        ld (ix+0),0             ; the shot is gone
        ld a,(iy+E_FL)          ; shielded: it bounces off
        cp TSHIM
        jp nc,sfx_tink
        ld (iy+E_FL),5
        dec (iy+E_HP)
        jp nz,sfx_ping
        push ix
        push iy
        pop ix
        call kill
        pop ix
        jp bombkill

; kill: IX = enemy: debris, points, the slot is free
kill:   ld a,(ix+E_BM)
        or (ix+E_CH)
        jr z,.nb
        ld hl,nbeam
        dec (hl)
.nb:    ld (ix+E_BM),0
        ld (ix+E_CH),0
        ld a,(ix+E_TY)
        or a
        jr nz,.w
        ld hl,TRI_V             ; the triangle's edges fly apart
        ld a,2*TRI_NV
        call vstep
        ld b,TRI_NV
        call project
        ld hl,TRI_E3
        ld b,3
        call debris
        ld hl,#0300             ; 300 points
        jr .pts
.w:     cp 1
        jr nz,.t
        ld hl,CUBE_V
        ld a,2*CUBE_NV
        call vstep
        ld b,CUBE_NV
        call project
        ld hl,CUBE_E
        ld b,CUBE_NE
        call debris
        ld hl,#0100
        jr .pts
.t:     ld hl,TOR_V
        ld a,2*TOR_NV
        call vstep
        ld b,TOR_NV
        call project
        ld hl,TOR_E
        ld b,TOR_NE/2           ; the rings
        call debris
        ld hl,#0150
.pts:   call addscore
        ld (ix+E_ST),0
        ld a,1
        ld (fdirty),a
        ld hl,nlive
        dec (hl)
        call sfx_boom
        jp trigone
TRI_E3: db 0,2,2,4,4,0

; ---------------------------------------------------------------- debris
; debris: HL = edges, B = count (VBUF projected, IX = the enemy): segments
; flying out from the middle
debris: push bc
        push hl
        ld iy,DEBR            ; a free segment
        ld b,NDEB
        ld de,DSIZE
.f:     ld a,(iy+0)
        or a
        jr z,.got
        add iy,de
        djnz .f
        pop hl
        pop bc
        ret
.got:   pop hl
        ld a,(hl)               ; the two ends
        inc hl
        push hl
        ld e,a
        ld d,0
        ld hl,VBUF
        add hl,de
        ld b,(hl)
        inc hl
        ld c,(hl)
        pop hl
        ld a,(hl)
        inc hl
        push hl
        ld e,a
        ld hl,VBUF
        add hl,de
        ld d,(hl)
        inc hl
        ld e,(hl)
        ld a,b                  ; middle x
        add a,d
        rra
        ld (iy+2),a
        ld (iy+1),128
        sub (ix+E_X)            ; flying out: (mid - centre)/4 + noise, 1/16 px
        call .vel
        ld (iy+5),a
        ld a,c                  ; middle y
        add a,e
        rra
        ld (iy+4),a
        ld (iy+3),128
        sub (ix+E_Y)
        call .vel
        sub 6                   ; and up a little
        ld (iy+6),a
        ld a,d                  ; half vector
        sub b
        sra a
        ld (iy+7),a
        ld a,e
        sub c
        sra a
        ld (iy+8),a
        call xrnd
        and 15
        add a,24
        ld (iy+0),a             ; life
        ld hl,dlive
        inc (hl)
        pop hl
        pop bc
        djnz debris
        ret
.vel:   push af                 ; A + random -4..3 (xrnd changes HL)
        call xrnd
        and 7
        sub 4
        ld l,a
        pop af
        add a,l
        ret

dlive:  db 0                    ; debris segments flying (0: skip the loops)
debrisstep:
        ld a,(dlive)
        or a
        ret z
        xor a
        ld (dlive),a
        ld iy,DEBR
        ld b,NDEB
.l:     ld a,(iy+0)
        or a
        jr z,.n
        ld hl,dlive
        inc (hl)
        dec (iy+0)
        ld a,(iy+5)             ; x += vx/16
        call .ext
        ld a,(iy+1)
        add a,e
        ld (iy+1),a
        ld a,(iy+2)
        adc a,d
        ld (iy+2),a
        ld a,(iy+6)
        call .ext
        ld a,(iy+3)
        add a,e
        ld (iy+3),a
        ld a,(iy+4)
        adc a,d
        ld (iy+4),a
        ld a,(iy+0)             ; falling
        and 1
        jr z,.n
        inc (iy+6)
.n:     ld de,DSIZE
        add iy,de
        djnz .l
        ret
.ext:   ld e,a                  ; DE = A*16, sign-extended
        rla
        sbc a,a
        ld d,a
        ex de,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        ret

drawdebris:
        ld a,(dlive)
        or a
        ret z
        ld a,3
        call setplane
        ld iy,DEBR
        ld b,NDEB
.l:     push bc
        ld a,(iy+0)
        or a
        jr z,.n
        ld a,(iy+2)
        sub (iy+7)
        ld b,a
        ld a,(iy+4)
        sub (iy+8)
        ld c,a
        ld a,(iy+2)
        add a,(iy+7)
        ld d,a
        ld a,(iy+4)
        add a,(iy+8)
        ld e,a
        ld a,c                  ; not into the city or the panel
        cp CITYTOP
        jr nc,.n
        cp 8
        jr c,.n
        ld a,e
        cp CITYTOP
        jr nc,.n
        cp 8
        jr c,.n
        push bc
        push de
        push iy                 ; (drawline changes IY)
        call drawline
        pop iy
        pop de
        pop bc
        ld a,b                  ; box: ordered corners
        cp d
        jr c,.ox
        ld a,d
        ld d,b
        ld b,a
.ox:    ld a,c
        cp e
        jr c,.oy
        ld a,e
        ld e,c
        ld c,a
.oy:    call addbox
.n:     ld de,DSIZE
        add iy,de
        pop bc
        djnz .l
        ret

; ---------------------------------------------------------------- the gun
gunstep:
        ld a,(ginv)
        or a
        jr z,.i
        dec a
        ld (ginv),a
.i:     ld a,(galive)
        or a
        ret z
        ld a,(gstate)
        cp GS_PLAY
        ret nz
        ld a,(gshld)            ; the shield runs down
        or a
        jr z,.s0
        dec a
        ld (gshld),a
.s0:    call udkeys             ; up: a shield, down: a monster bomb
        ld hl,udprev
        ld c,(hl)
        ld (hl),a
        ld b,a
        ld a,c
        cpl
        and b                   ; just pressed
        jr z,.nk
        rra
        push af
        call c,shieldon
        pop af
        rra
        call c,bombgo
.nk:    call lrkeys
        jp gs_mv

; udkeys: -> A = bit 0 up, bit 1 down held
udkeys: xor a
        ld (udnow),a
        ld a,0                  ; cursor up
        call kdown
        jr nz,.u
        ld a,72                 ; joystick up
        call kdown
        jr z,.nu
.u:     ld hl,udnow
        set 0,(hl)
.nu:    ld a,2                  ; cursor down
        call kdown
        jr nz,.d
        ld a,73                 ; joystick down
        call kdown
        jr z,.nd
.d:     ld hl,udnow
        set 1,(hl)
.nd:    ld a,(udnow)
        ret

; shieldon: a shield over the gun, if one is left
shieldon:
        ld a,(gshld)
        or a
        ret nz
        ld hl,shields
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ld a,SHT
        ld (gshld),a
        ld a,2
        ld (hudsp),a
        jp sfx_shield

; bombgo: a monster bomb, if one is held: every enemy out of the tunnel
; is gone, the sky flashes
bombgo: ld hl,bombs
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ld a,2
        ld (hudsp),a
        ld a,FLASHN
        ld (flasht),a
        ld b,0
.e:     push bc
        ld a,b
        call eaddr
        ld a,(ix+E_ST)
        cp 2
        call nc,kill
        pop bc
        inc b
        ld a,b
        cp NSLOT
        jr nz,.e
        jp sfx_bomb

; bombkill: an enemy was shot: every BOMBK of them earn a bomb
bombkill:
        ld hl,bkills
        inc (hl)
        ld a,(hl)
        cp BOMBK
        ret c
        ld (hl),0
        ld hl,bombs
        ld a,(hl)
        cp MAXBOMB
        ret nc
        inc (hl)
        ld a,2
        ld (hudsp),a
        call sfx_shield
        ld hl,MSG_BOMB
        ld a,80
        jp message

; lrkeys: -> A = the direction keys held: bit 0 left, bit 1 right
lrkeys: xor a                   ; (in gdir: kdown changes every register)
        ld (gdir),a
        ld a,8                  ; cursor left
        call kdown
        jr nz,.l
        ld a,74                 ; joystick left
        call kdown
        jr z,.nl
.l:     ld hl,gdir
        set 0,(hl)
.nl:    ld a,1                  ; cursor right
        call kdown
        jr nz,.r
        ld a,75                 ; joystick right
        call kdown
        jr z,.nr
.r:     ld hl,gdir
        set 1,(hl)
.nr:    ld a,(gdir)
        ret
gs_mv:
        ld c,a
        ld hl,(gxl)
        ld de,320               ; 1.25 pixels a step
        bit 0,c
        jr z,.ml
        or a
        sbc hl,de
        jr c,.lc                ; (below 0)
        ld a,h
        cp 2
        jr nc,.ml
.lc:    ld hl,2*256
.ml:    bit 1,c
        jr z,.st
        add hl,de
        ld a,h
        cp 142
        jr c,.st
        ld hl,142*256
.st:    ld (gxl),hl
        ret

drawgun:
        ld a,(galive)
        or a
        ret z
        call drawshield
        ld a,(ginv)             ; blinking while invulnerable
        and 4
        ret nz
        ld a,(gx)
        ld b,a
        ld c,GUNY
        push bc
        call gunsprite
        pop bc
        ld a,b
        add a,17
        ld d,a
        ld e,GUNY+GUNH-1
        jp addbox

; drawshield: the dome over the gun, shimmering, blinking in its last second
drawshield:
        ld a,(gshld)
        or a
        ret z
        cp 50
        jr nc,.on
        and 8
        ret nz
.on:    ld a,(inkt)             ; cyan / white
        and 4
        ld a,4
        jr z,.p
        ld a,7
.p:     ld (.pen+1),a
        ld a,(gx)
        sub SHOFS
        ld e,a                  ; E = the dome's left (may be off the screen)
        ld hl,SHDOME
        ld b,SHN
.l:     ld a,(hl)
        inc hl
        add a,e
        ld c,(hl)
        inc hl
        cp 160
        jr nc,.n
        push bc
        push de
        push hl
        ld b,a
.pen:   ld a,0
        call pset
        pop hl
        pop de
        pop bc
.n:     djnz .l
        ld a,(gx)               ; its box
        sub SHOFS
        jr nc,.b
        xor a
.b:     ld b,a
        ld a,(gx)
        add a,SHWID-1-SHOFS
        cp 160
        jr c,.b2
        ld a,159
.b2:    ld d,a
        ld c,SHY0
        ld e,SHY1
        jp addbox

; gunhit: a laser got the gun
gunhit: ld a,(galive)
        or a
        ret z
        xor a
        ld (galive),a
        push ix
        ld ix,GUNDUMMY          ; debris from the gun's outline
        ld a,(gx)
        add a,8
        ld (ix+E_X),a
        ld (ix+E_Y),GUNY+6
        ld hl,GUNOUT
        ld de,VBUF
        ld bc,12
        ldir
        ld hl,VBUF              ; place it
        ld b,6
.p:     ld a,(gx)
        add a,(hl)
        ld (hl),a
        inc hl
        ld a,(hl)
        add a,GUNY
        ld (hl),a
        inc hl
        djnz .p
        ld hl,GUNE
        ld b,6
        call debris
        pop ix
        call sfx_gundie
        jp gundead
GUNDUMMY: ds ESIZE
GUNOUT: db 1,9, 6,5, 8,0, 10,5, 15,9, 8,10
GUNE:   db 0,2, 2,4, 4,6, 6,8, 8,10, 10,0
