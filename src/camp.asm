; ------------------------------------------------------------------ camp.asm
; The campaign build for BLACK TRIANGLE TRILOGY (rasm -DCAMPAIGN=1, with the
; trilogy's src/ on the include path). Loaded by the campaign, the game skips
; its title, plays CWAVES waves at the campaign's difficulty and hands the
; result on: the city that is left. Run on its own, it is the ordinary game.
        include "campaign.inc"

CWAVES  equ 3
camp:   db 0                    ; 1: playing a campaign's stage
lvextra: db 0                   ; more head start beyond HARD

; campstart: if a campaign loaded us, start its stage
campstart:
        call incampaign
        ret nz
        ld a,1
        ld (camp),a
        ld a,(CB_DIFF)          ; 0-2: the levels; beyond, two more waves'
        cp 3                    ; head start a step
        jr c,.l
        sub 2
        add a,a
        ld (lvextra),a
        ld a,2
.l:     ld (level),a
        jp newgame

; campwon: the waves are over: the result is the city that is left
campwon:
        ld a,(citypc)
        jr campend
; camplost: game over: the city has fallen (0) or the guns are gone (half
; of what is left)
camplost:
        ld a,(citypc)
        srl a
campend:
        ld (CB_RES+2),a
        ld hl,score
        call addcscore
        ld a,ST_VERD
        ld (CB_STAGE),a
        ld hl,NM_STORY
        jp chain
