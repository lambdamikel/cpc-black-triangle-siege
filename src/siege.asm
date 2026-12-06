; =============================================================================
;  BLACK TRIANGLE SIEGE -- a fixed-gun shooter for the Amstrad CPC 464.
;  The black triangles, cubes and tori come out of the tunnel in the sky
;  one by one, form up and march down on the city. Original game. Z80,
;  assembled with RASM.
;  (C) 2026 Claude & LambdaMikel
;
;  Memory (64K, firmware off after loading):
;    #0000-#003F  restarts, #0038 = JP isr
;    #0100-#01FF  stack
;    #0200-#7FFF  code, tables, work areas
;    #8000-#BFFF  screen page B (R12=#20)
;    #C000-#FFFF  screen page A (R12=#30)
;  Screen: mode 0, 160 x 200, 80-byte lines (the standard size):
;    lines 0-7 the panel, 8-159 the sky, 160-199 the city.
; =============================================================================

STACK   equ #0200
FPSON   equ 0                   ; 1: frames per second in the panel
        ifndef CAMPAIGN
CAMPAIGN equ 0                  ; 1: the build for BLACK TRIANGLE TRILOGY (rasm -DCAMPAIGN=1)
        endif
BORDER  equ #44                 ; dark blue

        org #0200
start:  di
        ld sp,STACK
        jp init

ints:   dw 0                    ; 300 Hz counter
frames: dw 0                    ; 50 Hz counter
nrender: dw 0                   ; frames drawn
iph:    db 0                    ; interrupt phase, 0 = the one at VSYNC
flipreq: db 0                   ; R12 to set at the next VSYNC (0 = none)

; isr: 300 Hz. The interrupt 2 lines into VSYNC is phase 0; if it comes late
; (after a DI stretch) and VSYNC is over, the phase count still finds it.
; At phase 0 a pending page flip is done, the inks animated and the sound run.
isr:    push af
        push bc
        push hl
        push de
        push ix
        ld hl,(ints)
        inc hl
        ld (ints),hl
        ld b,#F5
        in a,(c)
        rra
        ld a,(iph)
        jr nc,.nv
        xor a
        jr .ph
.nv:    inc a
        cp 6
        jr c,.ph
        xor a
.ph:    ld (iph),a
        or a
        jr nz,.x
        ld hl,(frames)
        inc hl
        ld (frames),hl
        ld a,(flipreq)
        or a
        jr z,.s
        ld bc,#BC0C
        out (c),c
        inc b
        out (c),a
        xor a
        ld (flipreq),a
.s:     call inktick
isr_snd equ $
        call sound_tick
isr_x   equ $
.x:     pop ix
        pop de
        pop hl
        pop bc
        pop af
        ei
        ret

; ---------------------------------------------------------------- init
init:   ld hl,fontstub          ; the ROM font, while the firmware is intact
        ld de,#8000
        ld bc,fontstub_end-fontstub
        ldir
        call #8000
        ld a,#C3
        ld (#0038),a
        ld hl,isr
        ld (#0039),hl
        im 1
        ld bc,#7F8C             ; mode 0, ROMs off
        out (c),c
        ld hl,crtctab
        ld bc,#BC00
.cr:    out (c),c
        ld a,(hl)
        inc hl
        inc b
        out (c),a
        dec b
        inc c
        ld a,c
        cp 14
        jr nz,.cr
        ld bc,#7F10             ; the border
        out (c),c
        ld a,BORDER
        out (c),a
        ld hl,#8000             ; clear both pages
        ld de,#8001
        ld bc,#7FFF
        ld (hl),0
        ldir
        ld a,#80
        ld (backpg),a
        call setpage
        call setinks
        call titleinit
        ei
        if CAMPAIGN
        call campstart          ; a campaign's stage: straight into the game
        endif

; ---------------------------------------------------------------- main loop
main:
m_wait: ld a,(flipreq)          ; the page to draw on must not be shown any more
        or a
        jr nz,m_wait
m_clr:  call clrboxes
m_draw: call tundraw
m_obj:  call drawenemies
m_beam: call drawbeams
m_shot: call drawshots
m_deb:  call drawdebris
m_gun:  call drawgun
m_msg:  call drawmsg
m_hud:  call hud
        if FPSON
        call showfps
        endif
        ld a,(backpg)           ; show it at the next VSYNC
        rrca
        rrca
        and #30
        ld (flipreq),a
        ld a,(backpg)
        xor #40
        ld (backpg),a
        call setpage
        ld hl,(nrender)
        inc hl
        ld (nrender),hl
m_tick: call tick
        jp main

; tick: the frames since the last picture, one game step each (at most 4)
lastf:  dw 0
dtv:    db 0
tick:   ld hl,(frames)
        ld de,(lastf)
        ld (lastf),hl
        or a
        sbc hl,de
        ld a,l
        cp 5
        jr c,.d
        ld a,4
.d:     or a
        ret z
        ld (dtv),a
        call readkeys
.l:     call step
        ld hl,dtv
        dec (hl)
        jr nz,.l
        ret

; ---------------------------------------------------------------- fps
        if FPSON
fpsf:   dw 0
fpsn:   dw 0
fps:    db 0
showfps:
        ld hl,(frames)
        ld de,(fpsf)
        or a
        sbc hl,de
        ld a,l
        cp 50
        jr c,.p
        ld hl,(frames)
        ld (fpsf),hl
        ld hl,(nrender)
        ld de,(fpsn)
        ld (fpsn),hl
        or a
        sbc hl,de
        ld a,l
        ld (fps),a
.p:     ld a,(fps)
        ld l,a
        ld h,0
        ld b,2
        ld de,.t
        call fmtn
        ld a,7
        call settpen
        ld bc,8*256+0           ; panel line 0, byte 78? no: x byte 76
        ld de,76
        ld hl,.t
        jp puts3at
.t:     db "  ",0
        endif

; ---------------------------------------------------------------- inks
; INKS: the 16 inks (hardware colours); pens 1, 2 (and 5, 6) change per
; wave; pen 15 is the fire, cycled by inktick
INKS:   db #44                  ; 0 dark blue: the sky
        db #4A                  ; 1 the cubes (per wave)
        db #4D                  ; 2 the tori (per wave)
        db #54                  ; 3 black: the triangles, the buildings
        db #53                  ; 4 bright cyan: the tunnel
        db #4A                  ; 5 = 1 (a cube over the tunnel)
        db #4D                  ; 6 = 2
        db #4B                  ; 7 bright white
        db #4E                  ; 8 orange: debris, windows
        db #4C                  ; 9 bright red: the lasers
        db #5C                  ; 10 red: embers, haze
        db #4A                  ; 11 bright yellow: windows, shots, text
        db #40                  ; 12 grey
        db #58                  ; 13 magenta: haze, far towers
        db #47                  ; 14 pink: the lasers' core
        db #4E                  ; 15 fire (cycled)

setinks:
        ld hl,INKS
        ld bc,#7F00
.l:     out (c),c
        ld a,(hl)
        out (c),a
        inc hl
        inc c
        ld a,c
        cp 16
        jr nz,.l
        ret

; inktick: 50 Hz, from the interrupt: the fire flickers, the laser core
; pulses
FIRECOL: db #4E,#4C,#4A,#4C,#4E,#5C,#4C,#4A
inkt:   db 0
inktick:
        ld hl,inkt
        inc (hl)
        ld a,(hl)
        rrca
        rrca
        and 7
        ld e,a
        ld d,0
        ld hl,FIRECOL
        add hl,de
        ld bc,#7F0F
        out (c),c
        ld a,(hl)
        out (c),a
        ld a,(inkt)
        and 2
        ld a,#47                ; pink / bright white
        jr z,.c
        ld a,#4B
.c:     ld c,14
        out (c),c
        out (c),a
        ld a,(flasht)           ; a monster bomb: the sky flashes
        or a
        ret z
        dec a
        ld (flasht),a
        ld e,a
        ld d,0
        ld hl,FLASHC
        add hl,de
        ld bc,#7F00
        out (c),c
        ld a,(hl)
        out (c),a
        ret
; the sky's colours, last first: white, yellow, orange, red, back to blue
FLASHC: db #44,#44,#58,#5C,#5C,#4C,#4C,#4E,#4E,#4E
        db #4A,#4A,#43,#43,#43,#4B,#4B,#4B,#4B,#4B
FLASHN  equ $-FLASHC

        include "keys.asm"

fontstub:
        ld bc,#7F89             ; lower ROM on, mode 1
        out (c),c
        ld hl,#3800+32*8
        ld de,FONT8
        ld bc,96*8
        ldir
        ld bc,#7F8D             ; lower ROM off again
        out (c),c
        ret
fontstub_end:

crtctab: db 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0

        include "math.asm"
        include "screen.asm"
        include "line.asm"
        include "gfx.asm"
        include "text.asm"
        include "tunnel.asm"
        include "objects.asm"
        include "city.asm"
        include "game.asm"
        include "title.asm"
        if CAMPAIGN
        include "camp.asm"
        endif
        include "sound.asm"
        include "tables.inc"
        include "city.inc"
        include "lines.inc"
codeend:
; work areas (not in the file)
FONT8   equ codeend             ; ROM font, chars 32-127
ENEMY   equ FONT8 + 768         ; NSLOT enemies, ESIZE bytes each
SHOTS   equ ENEMY + NSLOT*ESIZE ; NSHOT shots
DEBR    equ SHOTS + NSHOT*SSIZE ; NDEB debris segments
BOXC    equ DEBR + NDEB*DSIZE ; the boxes drawn in page #C000
BOX8    equ BOXC + NBOX*4       ; ... in page #8000
HMAP    equ BOX8 + NBOX*4       ; the top of the city in each column
VBUF    equ (HMAP + 160 + 255) & #FF00 ; projected vertices (x, y bytes), a page
memend  equ VBUF + 2*24
        assert memend <= #8000
