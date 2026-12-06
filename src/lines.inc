; ---- XR0: x-major, left to right, plane 0
XR0_B0:
XR0_E0:
        set 7,(hl)
        sub c
        jr nc,XR0_B1
        add a,b
        pop de
        add hl,de
XR0_B1:
XR0_E1:
        set 6,(hl)
        sub c
        jr nc,XR0_B2
        add a,b
        pop de
        add hl,de
XR0_B2:
        inc hl
XR0_E2:
        set 7,(hl)
        sub c
        jr nc,XR0_B3
        add a,b
        pop de
        add hl,de
XR0_B3:
XR0_E3:
        set 6,(hl)
        sub c
        jr nc,XR0_B4
        add a,b
        pop de
        add hl,de
XR0_B4:
        inc hl
XR0_E4:
        set 7,(hl)
        sub c
        jr nc,XR0_B5
        add a,b
        pop de
        add hl,de
XR0_B5:
XR0_E5:
        set 6,(hl)
        sub c
        jr nc,XR0_B6
        add a,b
        pop de
        add hl,de
XR0_B6:
        inc hl
XR0_E6:
        set 7,(hl)
        sub c
        jr nc,XR0_B7
        add a,b
        pop de
        add hl,de
XR0_B7:
XR0_E7:
        set 6,(hl)
        sub c
        jr nc,XR0_B8
        add a,b
        pop de
        add hl,de
XR0_B8:
        inc hl
        dec ixl
        jp nz,XR0_E0
XR0_TJ:   jp 0                    ; patched: tail entry
XR0_T0_B0:
XR0_T0_E0:
        set 7,(hl)
        sub c
        jr nc,XR0_T0_B1
        add a,b
        pop de
        add hl,de
XR0_T0_B1:
XR0_T0_E1:
        set 6,(hl)
        sub c
        jr nc,XR0_T0_B2
        add a,b
        pop de
        add hl,de
XR0_T0_B2:
        inc hl
XR0_T0_E2:
        set 7,(hl)
        sub c
        jr nc,XR0_T0_B3
        add a,b
        pop de
        add hl,de
XR0_T0_B3:
XR0_T0_E3:
        set 6,(hl)
        sub c
        jr nc,XR0_T0_B4
        add a,b
        pop de
        add hl,de
XR0_T0_B4:
        inc hl
XR0_T0_E4:
        set 7,(hl)
        sub c
        jr nc,XR0_T0_B5
        add a,b
        pop de
        add hl,de
XR0_T0_B5:
XR0_T0_E5:
        set 6,(hl)
        sub c
        jr nc,XR0_T0_B6
        add a,b
        pop de
        add hl,de
XR0_T0_B6:
        inc hl
XR0_T0_E6:
        set 7,(hl)
        sub c
        jr nc,XR0_T0_B7
        add a,b
        pop de
        add hl,de
XR0_T0_B7:
        jp LINEDONE
XR0_T1_B0:
XR0_T1_E0:
        set 7,(hl)
        sub c
        jr nc,XR0_T1_B1
        add a,b
        pop de
        add hl,de
XR0_T1_B1:
XR0_T1_E1:
        set 6,(hl)
        sub c
        jr nc,XR0_T1_B2
        add a,b
        pop de
        add hl,de
XR0_T1_B2:
        inc hl
XR0_T1_E2:
        set 7,(hl)
        sub c
        jr nc,XR0_T1_B3
        add a,b
        pop de
        add hl,de
XR0_T1_B3:
XR0_T1_E3:
        set 6,(hl)
        sub c
        jr nc,XR0_T1_B4
        add a,b
        pop de
        add hl,de
XR0_T1_B4:
        inc hl
XR0_T1_E4:
        set 7,(hl)
        sub c
        jr nc,XR0_T1_B5
        add a,b
        pop de
        add hl,de
XR0_T1_B5:
XR0_T1_E5:
        set 6,(hl)
        sub c
        jr nc,XR0_T1_B6
        add a,b
        pop de
        add hl,de
XR0_T1_B6:
        inc hl
XR0_T1_E6:
        set 7,(hl)
        sub c
        jr nc,XR0_T1_B7
        add a,b
        pop de
        add hl,de
XR0_T1_B7:
XR0_T1_E7:
        set 6,(hl)
        sub c
        jr nc,XR0_T1_B8
        add a,b
        pop de
        add hl,de
XR0_T1_B8:
        jp LINEDONE
; ---- XR1: x-major, left to right, plane 1
XR1_B0:
XR1_E0:
        set 3,(hl)
        sub c
        jr nc,XR1_B1
        add a,b
        pop de
        add hl,de
XR1_B1:
XR1_E1:
        set 2,(hl)
        sub c
        jr nc,XR1_B2
        add a,b
        pop de
        add hl,de
XR1_B2:
        inc hl
XR1_E2:
        set 3,(hl)
        sub c
        jr nc,XR1_B3
        add a,b
        pop de
        add hl,de
XR1_B3:
XR1_E3:
        set 2,(hl)
        sub c
        jr nc,XR1_B4
        add a,b
        pop de
        add hl,de
XR1_B4:
        inc hl
XR1_E4:
        set 3,(hl)
        sub c
        jr nc,XR1_B5
        add a,b
        pop de
        add hl,de
XR1_B5:
XR1_E5:
        set 2,(hl)
        sub c
        jr nc,XR1_B6
        add a,b
        pop de
        add hl,de
XR1_B6:
        inc hl
XR1_E6:
        set 3,(hl)
        sub c
        jr nc,XR1_B7
        add a,b
        pop de
        add hl,de
XR1_B7:
XR1_E7:
        set 2,(hl)
        sub c
        jr nc,XR1_B8
        add a,b
        pop de
        add hl,de
XR1_B8:
        inc hl
        dec ixl
        jp nz,XR1_E0
XR1_TJ:   jp 0                    ; patched: tail entry
XR1_T0_B0:
XR1_T0_E0:
        set 3,(hl)
        sub c
        jr nc,XR1_T0_B1
        add a,b
        pop de
        add hl,de
XR1_T0_B1:
XR1_T0_E1:
        set 2,(hl)
        sub c
        jr nc,XR1_T0_B2
        add a,b
        pop de
        add hl,de
XR1_T0_B2:
        inc hl
XR1_T0_E2:
        set 3,(hl)
        sub c
        jr nc,XR1_T0_B3
        add a,b
        pop de
        add hl,de
XR1_T0_B3:
XR1_T0_E3:
        set 2,(hl)
        sub c
        jr nc,XR1_T0_B4
        add a,b
        pop de
        add hl,de
XR1_T0_B4:
        inc hl
XR1_T0_E4:
        set 3,(hl)
        sub c
        jr nc,XR1_T0_B5
        add a,b
        pop de
        add hl,de
XR1_T0_B5:
XR1_T0_E5:
        set 2,(hl)
        sub c
        jr nc,XR1_T0_B6
        add a,b
        pop de
        add hl,de
XR1_T0_B6:
        inc hl
XR1_T0_E6:
        set 3,(hl)
        sub c
        jr nc,XR1_T0_B7
        add a,b
        pop de
        add hl,de
XR1_T0_B7:
        jp LINEDONE
XR1_T1_B0:
XR1_T1_E0:
        set 3,(hl)
        sub c
        jr nc,XR1_T1_B1
        add a,b
        pop de
        add hl,de
XR1_T1_B1:
XR1_T1_E1:
        set 2,(hl)
        sub c
        jr nc,XR1_T1_B2
        add a,b
        pop de
        add hl,de
XR1_T1_B2:
        inc hl
XR1_T1_E2:
        set 3,(hl)
        sub c
        jr nc,XR1_T1_B3
        add a,b
        pop de
        add hl,de
XR1_T1_B3:
XR1_T1_E3:
        set 2,(hl)
        sub c
        jr nc,XR1_T1_B4
        add a,b
        pop de
        add hl,de
XR1_T1_B4:
        inc hl
XR1_T1_E4:
        set 3,(hl)
        sub c
        jr nc,XR1_T1_B5
        add a,b
        pop de
        add hl,de
XR1_T1_B5:
XR1_T1_E5:
        set 2,(hl)
        sub c
        jr nc,XR1_T1_B6
        add a,b
        pop de
        add hl,de
XR1_T1_B6:
        inc hl
XR1_T1_E6:
        set 3,(hl)
        sub c
        jr nc,XR1_T1_B7
        add a,b
        pop de
        add hl,de
XR1_T1_B7:
XR1_T1_E7:
        set 2,(hl)
        sub c
        jr nc,XR1_T1_B8
        add a,b
        pop de
        add hl,de
XR1_T1_B8:
        jp LINEDONE
; ---- XR2: x-major, left to right, plane 2
XR2_B0:
XR2_E0:
        set 5,(hl)
        sub c
        jr nc,XR2_B1
        add a,b
        pop de
        add hl,de
XR2_B1:
XR2_E1:
        set 4,(hl)
        sub c
        jr nc,XR2_B2
        add a,b
        pop de
        add hl,de
XR2_B2:
        inc hl
XR2_E2:
        set 5,(hl)
        sub c
        jr nc,XR2_B3
        add a,b
        pop de
        add hl,de
XR2_B3:
XR2_E3:
        set 4,(hl)
        sub c
        jr nc,XR2_B4
        add a,b
        pop de
        add hl,de
XR2_B4:
        inc hl
XR2_E4:
        set 5,(hl)
        sub c
        jr nc,XR2_B5
        add a,b
        pop de
        add hl,de
XR2_B5:
XR2_E5:
        set 4,(hl)
        sub c
        jr nc,XR2_B6
        add a,b
        pop de
        add hl,de
XR2_B6:
        inc hl
XR2_E6:
        set 5,(hl)
        sub c
        jr nc,XR2_B7
        add a,b
        pop de
        add hl,de
XR2_B7:
XR2_E7:
        set 4,(hl)
        sub c
        jr nc,XR2_B8
        add a,b
        pop de
        add hl,de
XR2_B8:
        inc hl
        dec ixl
        jp nz,XR2_E0
XR2_TJ:   jp 0                    ; patched: tail entry
XR2_T0_B0:
XR2_T0_E0:
        set 5,(hl)
        sub c
        jr nc,XR2_T0_B1
        add a,b
        pop de
        add hl,de
XR2_T0_B1:
XR2_T0_E1:
        set 4,(hl)
        sub c
        jr nc,XR2_T0_B2
        add a,b
        pop de
        add hl,de
XR2_T0_B2:
        inc hl
XR2_T0_E2:
        set 5,(hl)
        sub c
        jr nc,XR2_T0_B3
        add a,b
        pop de
        add hl,de
XR2_T0_B3:
XR2_T0_E3:
        set 4,(hl)
        sub c
        jr nc,XR2_T0_B4
        add a,b
        pop de
        add hl,de
XR2_T0_B4:
        inc hl
XR2_T0_E4:
        set 5,(hl)
        sub c
        jr nc,XR2_T0_B5
        add a,b
        pop de
        add hl,de
XR2_T0_B5:
XR2_T0_E5:
        set 4,(hl)
        sub c
        jr nc,XR2_T0_B6
        add a,b
        pop de
        add hl,de
XR2_T0_B6:
        inc hl
XR2_T0_E6:
        set 5,(hl)
        sub c
        jr nc,XR2_T0_B7
        add a,b
        pop de
        add hl,de
XR2_T0_B7:
        jp LINEDONE
XR2_T1_B0:
XR2_T1_E0:
        set 5,(hl)
        sub c
        jr nc,XR2_T1_B1
        add a,b
        pop de
        add hl,de
XR2_T1_B1:
XR2_T1_E1:
        set 4,(hl)
        sub c
        jr nc,XR2_T1_B2
        add a,b
        pop de
        add hl,de
XR2_T1_B2:
        inc hl
XR2_T1_E2:
        set 5,(hl)
        sub c
        jr nc,XR2_T1_B3
        add a,b
        pop de
        add hl,de
XR2_T1_B3:
XR2_T1_E3:
        set 4,(hl)
        sub c
        jr nc,XR2_T1_B4
        add a,b
        pop de
        add hl,de
XR2_T1_B4:
        inc hl
XR2_T1_E4:
        set 5,(hl)
        sub c
        jr nc,XR2_T1_B5
        add a,b
        pop de
        add hl,de
XR2_T1_B5:
XR2_T1_E5:
        set 4,(hl)
        sub c
        jr nc,XR2_T1_B6
        add a,b
        pop de
        add hl,de
XR2_T1_B6:
        inc hl
XR2_T1_E6:
        set 5,(hl)
        sub c
        jr nc,XR2_T1_B7
        add a,b
        pop de
        add hl,de
XR2_T1_B7:
XR2_T1_E7:
        set 4,(hl)
        sub c
        jr nc,XR2_T1_B8
        add a,b
        pop de
        add hl,de
XR2_T1_B8:
        jp LINEDONE
; ---- XR3: x-major, left to right, plane 3
XR3_B0:
XR3_E0:
        set 1,(hl)
        sub c
        jr nc,XR3_B1
        add a,b
        pop de
        add hl,de
XR3_B1:
XR3_E1:
        set 0,(hl)
        sub c
        jr nc,XR3_B2
        add a,b
        pop de
        add hl,de
XR3_B2:
        inc hl
XR3_E2:
        set 1,(hl)
        sub c
        jr nc,XR3_B3
        add a,b
        pop de
        add hl,de
XR3_B3:
XR3_E3:
        set 0,(hl)
        sub c
        jr nc,XR3_B4
        add a,b
        pop de
        add hl,de
XR3_B4:
        inc hl
XR3_E4:
        set 1,(hl)
        sub c
        jr nc,XR3_B5
        add a,b
        pop de
        add hl,de
XR3_B5:
XR3_E5:
        set 0,(hl)
        sub c
        jr nc,XR3_B6
        add a,b
        pop de
        add hl,de
XR3_B6:
        inc hl
XR3_E6:
        set 1,(hl)
        sub c
        jr nc,XR3_B7
        add a,b
        pop de
        add hl,de
XR3_B7:
XR3_E7:
        set 0,(hl)
        sub c
        jr nc,XR3_B8
        add a,b
        pop de
        add hl,de
XR3_B8:
        inc hl
        dec ixl
        jp nz,XR3_E0
XR3_TJ:   jp 0                    ; patched: tail entry
XR3_T0_B0:
XR3_T0_E0:
        set 1,(hl)
        sub c
        jr nc,XR3_T0_B1
        add a,b
        pop de
        add hl,de
XR3_T0_B1:
XR3_T0_E1:
        set 0,(hl)
        sub c
        jr nc,XR3_T0_B2
        add a,b
        pop de
        add hl,de
XR3_T0_B2:
        inc hl
XR3_T0_E2:
        set 1,(hl)
        sub c
        jr nc,XR3_T0_B3
        add a,b
        pop de
        add hl,de
XR3_T0_B3:
XR3_T0_E3:
        set 0,(hl)
        sub c
        jr nc,XR3_T0_B4
        add a,b
        pop de
        add hl,de
XR3_T0_B4:
        inc hl
XR3_T0_E4:
        set 1,(hl)
        sub c
        jr nc,XR3_T0_B5
        add a,b
        pop de
        add hl,de
XR3_T0_B5:
XR3_T0_E5:
        set 0,(hl)
        sub c
        jr nc,XR3_T0_B6
        add a,b
        pop de
        add hl,de
XR3_T0_B6:
        inc hl
XR3_T0_E6:
        set 1,(hl)
        sub c
        jr nc,XR3_T0_B7
        add a,b
        pop de
        add hl,de
XR3_T0_B7:
        jp LINEDONE
XR3_T1_B0:
XR3_T1_E0:
        set 1,(hl)
        sub c
        jr nc,XR3_T1_B1
        add a,b
        pop de
        add hl,de
XR3_T1_B1:
XR3_T1_E1:
        set 0,(hl)
        sub c
        jr nc,XR3_T1_B2
        add a,b
        pop de
        add hl,de
XR3_T1_B2:
        inc hl
XR3_T1_E2:
        set 1,(hl)
        sub c
        jr nc,XR3_T1_B3
        add a,b
        pop de
        add hl,de
XR3_T1_B3:
XR3_T1_E3:
        set 0,(hl)
        sub c
        jr nc,XR3_T1_B4
        add a,b
        pop de
        add hl,de
XR3_T1_B4:
        inc hl
XR3_T1_E4:
        set 1,(hl)
        sub c
        jr nc,XR3_T1_B5
        add a,b
        pop de
        add hl,de
XR3_T1_B5:
XR3_T1_E5:
        set 0,(hl)
        sub c
        jr nc,XR3_T1_B6
        add a,b
        pop de
        add hl,de
XR3_T1_B6:
        inc hl
XR3_T1_E6:
        set 1,(hl)
        sub c
        jr nc,XR3_T1_B7
        add a,b
        pop de
        add hl,de
XR3_T1_B7:
XR3_T1_E7:
        set 0,(hl)
        sub c
        jr nc,XR3_T1_B8
        add a,b
        pop de
        add hl,de
XR3_T1_B8:
        jp LINEDONE
; ---- YR0: y-major, top to bottom, x right, plane 0
YR0_P0_R0:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YR0_S0_0
YR0_P0_R1:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_S0_1
YR0_P0_R2:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YR0_S0_2
YR0_P0_R3:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_S0_3
YR0_P0_R4:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YR0_S0_4
YR0_P0_R5:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_S0_5
YR0_P0_R6:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YR0_S0_6
YR0_P0_R7:
        set 7,(hl)
        add hl,sp
        sub c
        jr c,YR0_S0_7
YR0_P0_R8:
        dec ixl
        jp nz,YR0_P0_R0
        ld de,YR0_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR0_S0_0:
        add a,b
        jp YR0_P1_R1
YR0_S0_1:
        add a,b
        jp YR0_P1_R2
YR0_S0_2:
        add a,b
        jp YR0_P1_R3
YR0_S0_3:
        add a,b
        jp YR0_P1_R4
YR0_S0_4:
        add a,b
        jp YR0_P1_R5
YR0_S0_5:
        add a,b
        jp YR0_P1_R6
YR0_S0_6:
        add a,b
        jp YR0_P1_R7
YR0_S0_7:
        add a,b
        jp YR0_P1_R8
YR0_P1_R0:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YR0_S1_0
YR0_P1_R1:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_S1_1
YR0_P1_R2:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YR0_S1_2
YR0_P1_R3:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_S1_3
YR0_P1_R4:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YR0_S1_4
YR0_P1_R5:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_S1_5
YR0_P1_R6:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YR0_S1_6
YR0_P1_R7:
        set 6,(hl)
        add hl,sp
        sub c
        jr c,YR0_S1_7
YR0_P1_R8:
        dec ixl
        jp nz,YR0_P1_R0
        ld de,YR0_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR0_S1_0:
        add a,b
        inc hl
        jp YR0_P0_R1
YR0_S1_1:
        add a,b
        inc hl
        jp YR0_P0_R2
YR0_S1_2:
        add a,b
        inc hl
        jp YR0_P0_R3
YR0_S1_3:
        add a,b
        inc hl
        jp YR0_P0_R4
YR0_S1_4:
        add a,b
        inc hl
        jp YR0_P0_R5
YR0_S1_5:
        add a,b
        inc hl
        jp YR0_P0_R6
YR0_S1_6:
        add a,b
        inc hl
        jp YR0_P0_R7
YR0_S1_7:
        add a,b
        inc hl
        jp YR0_P0_R8
YR0_T0_E0:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_0
YR0_T0_E1:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_1
YR0_T0_E2:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_2
YR0_T0_E3:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_3
YR0_T0_E4:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_4
YR0_T0_E5:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_5
YR0_T0_E6:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_6
YR0_T0_E7:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YR0_TS0_7
YR0_T0_E8:
        jp LINEDONE
YR0_TS0_0:
        add a,b
        jp YR0_T1_E1
YR0_TS0_1:
        add a,b
        jp YR0_T1_E2
YR0_TS0_2:
        add a,b
        jp YR0_T1_E3
YR0_TS0_3:
        add a,b
        jp YR0_T1_E4
YR0_TS0_4:
        add a,b
        jp YR0_T1_E5
YR0_TS0_5:
        add a,b
        jp YR0_T1_E6
YR0_TS0_6:
        add a,b
        jp YR0_T1_E7
YR0_TS0_7:
        add a,b
        jp YR0_T1_E8
YR0_T1_E0:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_0
YR0_T1_E1:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_1
YR0_T1_E2:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_2
YR0_T1_E3:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_3
YR0_T1_E4:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_4
YR0_T1_E5:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_5
YR0_T1_E6:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_6
YR0_T1_E7:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YR0_TS1_7
YR0_T1_E8:
        jp LINEDONE
YR0_TS1_0:
        add a,b
        inc hl
        jp YR0_T0_E1
YR0_TS1_1:
        add a,b
        inc hl
        jp YR0_T0_E2
YR0_TS1_2:
        add a,b
        inc hl
        jp YR0_T0_E3
YR0_TS1_3:
        add a,b
        inc hl
        jp YR0_T0_E4
YR0_TS1_4:
        add a,b
        inc hl
        jp YR0_T0_E5
YR0_TS1_5:
        add a,b
        inc hl
        jp YR0_T0_E6
YR0_TS1_6:
        add a,b
        inc hl
        jp YR0_T0_E7
YR0_TS1_7:
        add a,b
        inc hl
        jp YR0_T0_E8
; ---- YL0: y-major, top to bottom, x left, plane 0
YL0_P1_R0:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YL0_S1_0
YL0_P1_R1:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_S1_1
YL0_P1_R2:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YL0_S1_2
YL0_P1_R3:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_S1_3
YL0_P1_R4:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YL0_S1_4
YL0_P1_R5:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_S1_5
YL0_P1_R6:
        set 6,(hl)
        set 3,h
        sub c
        jr c,YL0_S1_6
YL0_P1_R7:
        set 6,(hl)
        add hl,sp
        sub c
        jr c,YL0_S1_7
YL0_P1_R8:
        dec ixl
        jp nz,YL0_P1_R0
        ld de,YL0_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL0_S1_0:
        add a,b
        jp YL0_P0_R1
YL0_S1_1:
        add a,b
        jp YL0_P0_R2
YL0_S1_2:
        add a,b
        jp YL0_P0_R3
YL0_S1_3:
        add a,b
        jp YL0_P0_R4
YL0_S1_4:
        add a,b
        jp YL0_P0_R5
YL0_S1_5:
        add a,b
        jp YL0_P0_R6
YL0_S1_6:
        add a,b
        jp YL0_P0_R7
YL0_S1_7:
        add a,b
        jp YL0_P0_R8
YL0_P0_R0:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YL0_S0_0
YL0_P0_R1:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_S0_1
YL0_P0_R2:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YL0_S0_2
YL0_P0_R3:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_S0_3
YL0_P0_R4:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YL0_S0_4
YL0_P0_R5:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_S0_5
YL0_P0_R6:
        set 7,(hl)
        set 3,h
        sub c
        jr c,YL0_S0_6
YL0_P0_R7:
        set 7,(hl)
        add hl,sp
        sub c
        jr c,YL0_S0_7
YL0_P0_R8:
        dec ixl
        jp nz,YL0_P0_R0
        ld de,YL0_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL0_S0_0:
        add a,b
        dec hl
        jp YL0_P1_R1
YL0_S0_1:
        add a,b
        dec hl
        jp YL0_P1_R2
YL0_S0_2:
        add a,b
        dec hl
        jp YL0_P1_R3
YL0_S0_3:
        add a,b
        dec hl
        jp YL0_P1_R4
YL0_S0_4:
        add a,b
        dec hl
        jp YL0_P1_R5
YL0_S0_5:
        add a,b
        dec hl
        jp YL0_P1_R6
YL0_S0_6:
        add a,b
        dec hl
        jp YL0_P1_R7
YL0_S0_7:
        add a,b
        dec hl
        jp YL0_P1_R8
YL0_T1_E0:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_0
YL0_T1_E1:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_1
YL0_T1_E2:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_2
YL0_T1_E3:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_3
YL0_T1_E4:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_4
YL0_T1_E5:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_5
YL0_T1_E6:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_6
YL0_T1_E7:
        set 6,(hl)
        add hl,de
        sub c
        jr c,YL0_TS1_7
YL0_T1_E8:
        jp LINEDONE
YL0_TS1_0:
        add a,b
        jp YL0_T0_E1
YL0_TS1_1:
        add a,b
        jp YL0_T0_E2
YL0_TS1_2:
        add a,b
        jp YL0_T0_E3
YL0_TS1_3:
        add a,b
        jp YL0_T0_E4
YL0_TS1_4:
        add a,b
        jp YL0_T0_E5
YL0_TS1_5:
        add a,b
        jp YL0_T0_E6
YL0_TS1_6:
        add a,b
        jp YL0_T0_E7
YL0_TS1_7:
        add a,b
        jp YL0_T0_E8
YL0_T0_E0:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_0
YL0_T0_E1:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_1
YL0_T0_E2:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_2
YL0_T0_E3:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_3
YL0_T0_E4:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_4
YL0_T0_E5:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_5
YL0_T0_E6:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_6
YL0_T0_E7:
        set 7,(hl)
        add hl,de
        sub c
        jr c,YL0_TS0_7
YL0_T0_E8:
        jp LINEDONE
YL0_TS0_0:
        add a,b
        dec hl
        jp YL0_T1_E1
YL0_TS0_1:
        add a,b
        dec hl
        jp YL0_T1_E2
YL0_TS0_2:
        add a,b
        dec hl
        jp YL0_T1_E3
YL0_TS0_3:
        add a,b
        dec hl
        jp YL0_T1_E4
YL0_TS0_4:
        add a,b
        dec hl
        jp YL0_T1_E5
YL0_TS0_5:
        add a,b
        dec hl
        jp YL0_T1_E6
YL0_TS0_6:
        add a,b
        dec hl
        jp YL0_T1_E7
YL0_TS0_7:
        add a,b
        dec hl
        jp YL0_T1_E8
; ---- YR1: y-major, top to bottom, x right, plane 1
YR1_P0_R0:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YR1_S0_0
YR1_P0_R1:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_S0_1
YR1_P0_R2:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YR1_S0_2
YR1_P0_R3:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_S0_3
YR1_P0_R4:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YR1_S0_4
YR1_P0_R5:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_S0_5
YR1_P0_R6:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YR1_S0_6
YR1_P0_R7:
        set 3,(hl)
        add hl,sp
        sub c
        jr c,YR1_S0_7
YR1_P0_R8:
        dec ixl
        jp nz,YR1_P0_R0
        ld de,YR1_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR1_S0_0:
        add a,b
        jp YR1_P1_R1
YR1_S0_1:
        add a,b
        jp YR1_P1_R2
YR1_S0_2:
        add a,b
        jp YR1_P1_R3
YR1_S0_3:
        add a,b
        jp YR1_P1_R4
YR1_S0_4:
        add a,b
        jp YR1_P1_R5
YR1_S0_5:
        add a,b
        jp YR1_P1_R6
YR1_S0_6:
        add a,b
        jp YR1_P1_R7
YR1_S0_7:
        add a,b
        jp YR1_P1_R8
YR1_P1_R0:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YR1_S1_0
YR1_P1_R1:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_S1_1
YR1_P1_R2:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YR1_S1_2
YR1_P1_R3:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_S1_3
YR1_P1_R4:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YR1_S1_4
YR1_P1_R5:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_S1_5
YR1_P1_R6:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YR1_S1_6
YR1_P1_R7:
        set 2,(hl)
        add hl,sp
        sub c
        jr c,YR1_S1_7
YR1_P1_R8:
        dec ixl
        jp nz,YR1_P1_R0
        ld de,YR1_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR1_S1_0:
        add a,b
        inc hl
        jp YR1_P0_R1
YR1_S1_1:
        add a,b
        inc hl
        jp YR1_P0_R2
YR1_S1_2:
        add a,b
        inc hl
        jp YR1_P0_R3
YR1_S1_3:
        add a,b
        inc hl
        jp YR1_P0_R4
YR1_S1_4:
        add a,b
        inc hl
        jp YR1_P0_R5
YR1_S1_5:
        add a,b
        inc hl
        jp YR1_P0_R6
YR1_S1_6:
        add a,b
        inc hl
        jp YR1_P0_R7
YR1_S1_7:
        add a,b
        inc hl
        jp YR1_P0_R8
YR1_T0_E0:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_0
YR1_T0_E1:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_1
YR1_T0_E2:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_2
YR1_T0_E3:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_3
YR1_T0_E4:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_4
YR1_T0_E5:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_5
YR1_T0_E6:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_6
YR1_T0_E7:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YR1_TS0_7
YR1_T0_E8:
        jp LINEDONE
YR1_TS0_0:
        add a,b
        jp YR1_T1_E1
YR1_TS0_1:
        add a,b
        jp YR1_T1_E2
YR1_TS0_2:
        add a,b
        jp YR1_T1_E3
YR1_TS0_3:
        add a,b
        jp YR1_T1_E4
YR1_TS0_4:
        add a,b
        jp YR1_T1_E5
YR1_TS0_5:
        add a,b
        jp YR1_T1_E6
YR1_TS0_6:
        add a,b
        jp YR1_T1_E7
YR1_TS0_7:
        add a,b
        jp YR1_T1_E8
YR1_T1_E0:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_0
YR1_T1_E1:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_1
YR1_T1_E2:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_2
YR1_T1_E3:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_3
YR1_T1_E4:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_4
YR1_T1_E5:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_5
YR1_T1_E6:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_6
YR1_T1_E7:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YR1_TS1_7
YR1_T1_E8:
        jp LINEDONE
YR1_TS1_0:
        add a,b
        inc hl
        jp YR1_T0_E1
YR1_TS1_1:
        add a,b
        inc hl
        jp YR1_T0_E2
YR1_TS1_2:
        add a,b
        inc hl
        jp YR1_T0_E3
YR1_TS1_3:
        add a,b
        inc hl
        jp YR1_T0_E4
YR1_TS1_4:
        add a,b
        inc hl
        jp YR1_T0_E5
YR1_TS1_5:
        add a,b
        inc hl
        jp YR1_T0_E6
YR1_TS1_6:
        add a,b
        inc hl
        jp YR1_T0_E7
YR1_TS1_7:
        add a,b
        inc hl
        jp YR1_T0_E8
; ---- YL1: y-major, top to bottom, x left, plane 1
YL1_P1_R0:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YL1_S1_0
YL1_P1_R1:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_S1_1
YL1_P1_R2:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YL1_S1_2
YL1_P1_R3:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_S1_3
YL1_P1_R4:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YL1_S1_4
YL1_P1_R5:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_S1_5
YL1_P1_R6:
        set 2,(hl)
        set 3,h
        sub c
        jr c,YL1_S1_6
YL1_P1_R7:
        set 2,(hl)
        add hl,sp
        sub c
        jr c,YL1_S1_7
YL1_P1_R8:
        dec ixl
        jp nz,YL1_P1_R0
        ld de,YL1_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL1_S1_0:
        add a,b
        jp YL1_P0_R1
YL1_S1_1:
        add a,b
        jp YL1_P0_R2
YL1_S1_2:
        add a,b
        jp YL1_P0_R3
YL1_S1_3:
        add a,b
        jp YL1_P0_R4
YL1_S1_4:
        add a,b
        jp YL1_P0_R5
YL1_S1_5:
        add a,b
        jp YL1_P0_R6
YL1_S1_6:
        add a,b
        jp YL1_P0_R7
YL1_S1_7:
        add a,b
        jp YL1_P0_R8
YL1_P0_R0:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YL1_S0_0
YL1_P0_R1:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_S0_1
YL1_P0_R2:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YL1_S0_2
YL1_P0_R3:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_S0_3
YL1_P0_R4:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YL1_S0_4
YL1_P0_R5:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_S0_5
YL1_P0_R6:
        set 3,(hl)
        set 3,h
        sub c
        jr c,YL1_S0_6
YL1_P0_R7:
        set 3,(hl)
        add hl,sp
        sub c
        jr c,YL1_S0_7
YL1_P0_R8:
        dec ixl
        jp nz,YL1_P0_R0
        ld de,YL1_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL1_S0_0:
        add a,b
        dec hl
        jp YL1_P1_R1
YL1_S0_1:
        add a,b
        dec hl
        jp YL1_P1_R2
YL1_S0_2:
        add a,b
        dec hl
        jp YL1_P1_R3
YL1_S0_3:
        add a,b
        dec hl
        jp YL1_P1_R4
YL1_S0_4:
        add a,b
        dec hl
        jp YL1_P1_R5
YL1_S0_5:
        add a,b
        dec hl
        jp YL1_P1_R6
YL1_S0_6:
        add a,b
        dec hl
        jp YL1_P1_R7
YL1_S0_7:
        add a,b
        dec hl
        jp YL1_P1_R8
YL1_T1_E0:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_0
YL1_T1_E1:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_1
YL1_T1_E2:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_2
YL1_T1_E3:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_3
YL1_T1_E4:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_4
YL1_T1_E5:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_5
YL1_T1_E6:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_6
YL1_T1_E7:
        set 2,(hl)
        add hl,de
        sub c
        jr c,YL1_TS1_7
YL1_T1_E8:
        jp LINEDONE
YL1_TS1_0:
        add a,b
        jp YL1_T0_E1
YL1_TS1_1:
        add a,b
        jp YL1_T0_E2
YL1_TS1_2:
        add a,b
        jp YL1_T0_E3
YL1_TS1_3:
        add a,b
        jp YL1_T0_E4
YL1_TS1_4:
        add a,b
        jp YL1_T0_E5
YL1_TS1_5:
        add a,b
        jp YL1_T0_E6
YL1_TS1_6:
        add a,b
        jp YL1_T0_E7
YL1_TS1_7:
        add a,b
        jp YL1_T0_E8
YL1_T0_E0:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_0
YL1_T0_E1:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_1
YL1_T0_E2:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_2
YL1_T0_E3:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_3
YL1_T0_E4:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_4
YL1_T0_E5:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_5
YL1_T0_E6:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_6
YL1_T0_E7:
        set 3,(hl)
        add hl,de
        sub c
        jr c,YL1_TS0_7
YL1_T0_E8:
        jp LINEDONE
YL1_TS0_0:
        add a,b
        dec hl
        jp YL1_T1_E1
YL1_TS0_1:
        add a,b
        dec hl
        jp YL1_T1_E2
YL1_TS0_2:
        add a,b
        dec hl
        jp YL1_T1_E3
YL1_TS0_3:
        add a,b
        dec hl
        jp YL1_T1_E4
YL1_TS0_4:
        add a,b
        dec hl
        jp YL1_T1_E5
YL1_TS0_5:
        add a,b
        dec hl
        jp YL1_T1_E6
YL1_TS0_6:
        add a,b
        dec hl
        jp YL1_T1_E7
YL1_TS0_7:
        add a,b
        dec hl
        jp YL1_T1_E8
; ---- YR2: y-major, top to bottom, x right, plane 2
YR2_P0_R0:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YR2_S0_0
YR2_P0_R1:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_S0_1
YR2_P0_R2:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YR2_S0_2
YR2_P0_R3:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_S0_3
YR2_P0_R4:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YR2_S0_4
YR2_P0_R5:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_S0_5
YR2_P0_R6:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YR2_S0_6
YR2_P0_R7:
        set 5,(hl)
        add hl,sp
        sub c
        jr c,YR2_S0_7
YR2_P0_R8:
        dec ixl
        jp nz,YR2_P0_R0
        ld de,YR2_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR2_S0_0:
        add a,b
        jp YR2_P1_R1
YR2_S0_1:
        add a,b
        jp YR2_P1_R2
YR2_S0_2:
        add a,b
        jp YR2_P1_R3
YR2_S0_3:
        add a,b
        jp YR2_P1_R4
YR2_S0_4:
        add a,b
        jp YR2_P1_R5
YR2_S0_5:
        add a,b
        jp YR2_P1_R6
YR2_S0_6:
        add a,b
        jp YR2_P1_R7
YR2_S0_7:
        add a,b
        jp YR2_P1_R8
YR2_P1_R0:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YR2_S1_0
YR2_P1_R1:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_S1_1
YR2_P1_R2:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YR2_S1_2
YR2_P1_R3:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_S1_3
YR2_P1_R4:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YR2_S1_4
YR2_P1_R5:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_S1_5
YR2_P1_R6:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YR2_S1_6
YR2_P1_R7:
        set 4,(hl)
        add hl,sp
        sub c
        jr c,YR2_S1_7
YR2_P1_R8:
        dec ixl
        jp nz,YR2_P1_R0
        ld de,YR2_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR2_S1_0:
        add a,b
        inc hl
        jp YR2_P0_R1
YR2_S1_1:
        add a,b
        inc hl
        jp YR2_P0_R2
YR2_S1_2:
        add a,b
        inc hl
        jp YR2_P0_R3
YR2_S1_3:
        add a,b
        inc hl
        jp YR2_P0_R4
YR2_S1_4:
        add a,b
        inc hl
        jp YR2_P0_R5
YR2_S1_5:
        add a,b
        inc hl
        jp YR2_P0_R6
YR2_S1_6:
        add a,b
        inc hl
        jp YR2_P0_R7
YR2_S1_7:
        add a,b
        inc hl
        jp YR2_P0_R8
YR2_T0_E0:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_0
YR2_T0_E1:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_1
YR2_T0_E2:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_2
YR2_T0_E3:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_3
YR2_T0_E4:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_4
YR2_T0_E5:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_5
YR2_T0_E6:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_6
YR2_T0_E7:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YR2_TS0_7
YR2_T0_E8:
        jp LINEDONE
YR2_TS0_0:
        add a,b
        jp YR2_T1_E1
YR2_TS0_1:
        add a,b
        jp YR2_T1_E2
YR2_TS0_2:
        add a,b
        jp YR2_T1_E3
YR2_TS0_3:
        add a,b
        jp YR2_T1_E4
YR2_TS0_4:
        add a,b
        jp YR2_T1_E5
YR2_TS0_5:
        add a,b
        jp YR2_T1_E6
YR2_TS0_6:
        add a,b
        jp YR2_T1_E7
YR2_TS0_7:
        add a,b
        jp YR2_T1_E8
YR2_T1_E0:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_0
YR2_T1_E1:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_1
YR2_T1_E2:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_2
YR2_T1_E3:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_3
YR2_T1_E4:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_4
YR2_T1_E5:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_5
YR2_T1_E6:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_6
YR2_T1_E7:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YR2_TS1_7
YR2_T1_E8:
        jp LINEDONE
YR2_TS1_0:
        add a,b
        inc hl
        jp YR2_T0_E1
YR2_TS1_1:
        add a,b
        inc hl
        jp YR2_T0_E2
YR2_TS1_2:
        add a,b
        inc hl
        jp YR2_T0_E3
YR2_TS1_3:
        add a,b
        inc hl
        jp YR2_T0_E4
YR2_TS1_4:
        add a,b
        inc hl
        jp YR2_T0_E5
YR2_TS1_5:
        add a,b
        inc hl
        jp YR2_T0_E6
YR2_TS1_6:
        add a,b
        inc hl
        jp YR2_T0_E7
YR2_TS1_7:
        add a,b
        inc hl
        jp YR2_T0_E8
; ---- YL2: y-major, top to bottom, x left, plane 2
YL2_P1_R0:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YL2_S1_0
YL2_P1_R1:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_S1_1
YL2_P1_R2:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YL2_S1_2
YL2_P1_R3:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_S1_3
YL2_P1_R4:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YL2_S1_4
YL2_P1_R5:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_S1_5
YL2_P1_R6:
        set 4,(hl)
        set 3,h
        sub c
        jr c,YL2_S1_6
YL2_P1_R7:
        set 4,(hl)
        add hl,sp
        sub c
        jr c,YL2_S1_7
YL2_P1_R8:
        dec ixl
        jp nz,YL2_P1_R0
        ld de,YL2_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL2_S1_0:
        add a,b
        jp YL2_P0_R1
YL2_S1_1:
        add a,b
        jp YL2_P0_R2
YL2_S1_2:
        add a,b
        jp YL2_P0_R3
YL2_S1_3:
        add a,b
        jp YL2_P0_R4
YL2_S1_4:
        add a,b
        jp YL2_P0_R5
YL2_S1_5:
        add a,b
        jp YL2_P0_R6
YL2_S1_6:
        add a,b
        jp YL2_P0_R7
YL2_S1_7:
        add a,b
        jp YL2_P0_R8
YL2_P0_R0:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YL2_S0_0
YL2_P0_R1:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_S0_1
YL2_P0_R2:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YL2_S0_2
YL2_P0_R3:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_S0_3
YL2_P0_R4:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YL2_S0_4
YL2_P0_R5:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_S0_5
YL2_P0_R6:
        set 5,(hl)
        set 3,h
        sub c
        jr c,YL2_S0_6
YL2_P0_R7:
        set 5,(hl)
        add hl,sp
        sub c
        jr c,YL2_S0_7
YL2_P0_R8:
        dec ixl
        jp nz,YL2_P0_R0
        ld de,YL2_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL2_S0_0:
        add a,b
        dec hl
        jp YL2_P1_R1
YL2_S0_1:
        add a,b
        dec hl
        jp YL2_P1_R2
YL2_S0_2:
        add a,b
        dec hl
        jp YL2_P1_R3
YL2_S0_3:
        add a,b
        dec hl
        jp YL2_P1_R4
YL2_S0_4:
        add a,b
        dec hl
        jp YL2_P1_R5
YL2_S0_5:
        add a,b
        dec hl
        jp YL2_P1_R6
YL2_S0_6:
        add a,b
        dec hl
        jp YL2_P1_R7
YL2_S0_7:
        add a,b
        dec hl
        jp YL2_P1_R8
YL2_T1_E0:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_0
YL2_T1_E1:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_1
YL2_T1_E2:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_2
YL2_T1_E3:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_3
YL2_T1_E4:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_4
YL2_T1_E5:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_5
YL2_T1_E6:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_6
YL2_T1_E7:
        set 4,(hl)
        add hl,de
        sub c
        jr c,YL2_TS1_7
YL2_T1_E8:
        jp LINEDONE
YL2_TS1_0:
        add a,b
        jp YL2_T0_E1
YL2_TS1_1:
        add a,b
        jp YL2_T0_E2
YL2_TS1_2:
        add a,b
        jp YL2_T0_E3
YL2_TS1_3:
        add a,b
        jp YL2_T0_E4
YL2_TS1_4:
        add a,b
        jp YL2_T0_E5
YL2_TS1_5:
        add a,b
        jp YL2_T0_E6
YL2_TS1_6:
        add a,b
        jp YL2_T0_E7
YL2_TS1_7:
        add a,b
        jp YL2_T0_E8
YL2_T0_E0:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_0
YL2_T0_E1:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_1
YL2_T0_E2:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_2
YL2_T0_E3:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_3
YL2_T0_E4:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_4
YL2_T0_E5:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_5
YL2_T0_E6:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_6
YL2_T0_E7:
        set 5,(hl)
        add hl,de
        sub c
        jr c,YL2_TS0_7
YL2_T0_E8:
        jp LINEDONE
YL2_TS0_0:
        add a,b
        dec hl
        jp YL2_T1_E1
YL2_TS0_1:
        add a,b
        dec hl
        jp YL2_T1_E2
YL2_TS0_2:
        add a,b
        dec hl
        jp YL2_T1_E3
YL2_TS0_3:
        add a,b
        dec hl
        jp YL2_T1_E4
YL2_TS0_4:
        add a,b
        dec hl
        jp YL2_T1_E5
YL2_TS0_5:
        add a,b
        dec hl
        jp YL2_T1_E6
YL2_TS0_6:
        add a,b
        dec hl
        jp YL2_T1_E7
YL2_TS0_7:
        add a,b
        dec hl
        jp YL2_T1_E8
; ---- YR3: y-major, top to bottom, x right, plane 3
YR3_P0_R0:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YR3_S0_0
YR3_P0_R1:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_S0_1
YR3_P0_R2:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YR3_S0_2
YR3_P0_R3:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_S0_3
YR3_P0_R4:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YR3_S0_4
YR3_P0_R5:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_S0_5
YR3_P0_R6:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YR3_S0_6
YR3_P0_R7:
        set 1,(hl)
        add hl,sp
        sub c
        jr c,YR3_S0_7
YR3_P0_R8:
        dec ixl
        jp nz,YR3_P0_R0
        ld de,YR3_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR3_S0_0:
        add a,b
        jp YR3_P1_R1
YR3_S0_1:
        add a,b
        jp YR3_P1_R2
YR3_S0_2:
        add a,b
        jp YR3_P1_R3
YR3_S0_3:
        add a,b
        jp YR3_P1_R4
YR3_S0_4:
        add a,b
        jp YR3_P1_R5
YR3_S0_5:
        add a,b
        jp YR3_P1_R6
YR3_S0_6:
        add a,b
        jp YR3_P1_R7
YR3_S0_7:
        add a,b
        jp YR3_P1_R8
YR3_P1_R0:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YR3_S1_0
YR3_P1_R1:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_S1_1
YR3_P1_R2:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YR3_S1_2
YR3_P1_R3:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_S1_3
YR3_P1_R4:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YR3_S1_4
YR3_P1_R5:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_S1_5
YR3_P1_R6:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YR3_S1_6
YR3_P1_R7:
        set 0,(hl)
        add hl,sp
        sub c
        jr c,YR3_S1_7
YR3_P1_R8:
        dec ixl
        jp nz,YR3_P1_R0
        ld de,YR3_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YR3_S1_0:
        add a,b
        inc hl
        jp YR3_P0_R1
YR3_S1_1:
        add a,b
        inc hl
        jp YR3_P0_R2
YR3_S1_2:
        add a,b
        inc hl
        jp YR3_P0_R3
YR3_S1_3:
        add a,b
        inc hl
        jp YR3_P0_R4
YR3_S1_4:
        add a,b
        inc hl
        jp YR3_P0_R5
YR3_S1_5:
        add a,b
        inc hl
        jp YR3_P0_R6
YR3_S1_6:
        add a,b
        inc hl
        jp YR3_P0_R7
YR3_S1_7:
        add a,b
        inc hl
        jp YR3_P0_R8
YR3_T0_E0:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_0
YR3_T0_E1:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_1
YR3_T0_E2:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_2
YR3_T0_E3:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_3
YR3_T0_E4:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_4
YR3_T0_E5:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_5
YR3_T0_E6:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_6
YR3_T0_E7:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YR3_TS0_7
YR3_T0_E8:
        jp LINEDONE
YR3_TS0_0:
        add a,b
        jp YR3_T1_E1
YR3_TS0_1:
        add a,b
        jp YR3_T1_E2
YR3_TS0_2:
        add a,b
        jp YR3_T1_E3
YR3_TS0_3:
        add a,b
        jp YR3_T1_E4
YR3_TS0_4:
        add a,b
        jp YR3_T1_E5
YR3_TS0_5:
        add a,b
        jp YR3_T1_E6
YR3_TS0_6:
        add a,b
        jp YR3_T1_E7
YR3_TS0_7:
        add a,b
        jp YR3_T1_E8
YR3_T1_E0:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_0
YR3_T1_E1:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_1
YR3_T1_E2:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_2
YR3_T1_E3:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_3
YR3_T1_E4:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_4
YR3_T1_E5:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_5
YR3_T1_E6:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_6
YR3_T1_E7:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YR3_TS1_7
YR3_T1_E8:
        jp LINEDONE
YR3_TS1_0:
        add a,b
        inc hl
        jp YR3_T0_E1
YR3_TS1_1:
        add a,b
        inc hl
        jp YR3_T0_E2
YR3_TS1_2:
        add a,b
        inc hl
        jp YR3_T0_E3
YR3_TS1_3:
        add a,b
        inc hl
        jp YR3_T0_E4
YR3_TS1_4:
        add a,b
        inc hl
        jp YR3_T0_E5
YR3_TS1_5:
        add a,b
        inc hl
        jp YR3_T0_E6
YR3_TS1_6:
        add a,b
        inc hl
        jp YR3_T0_E7
YR3_TS1_7:
        add a,b
        inc hl
        jp YR3_T0_E8
; ---- YL3: y-major, top to bottom, x left, plane 3
YL3_P1_R0:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YL3_S1_0
YL3_P1_R1:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_S1_1
YL3_P1_R2:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YL3_S1_2
YL3_P1_R3:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_S1_3
YL3_P1_R4:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YL3_S1_4
YL3_P1_R5:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_S1_5
YL3_P1_R6:
        set 0,(hl)
        set 3,h
        sub c
        jr c,YL3_S1_6
YL3_P1_R7:
        set 0,(hl)
        add hl,sp
        sub c
        jr c,YL3_S1_7
YL3_P1_R8:
        dec ixl
        jp nz,YL3_P1_R0
        ld de,YL3_T1_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL3_S1_0:
        add a,b
        jp YL3_P0_R1
YL3_S1_1:
        add a,b
        jp YL3_P0_R2
YL3_S1_2:
        add a,b
        jp YL3_P0_R3
YL3_S1_3:
        add a,b
        jp YL3_P0_R4
YL3_S1_4:
        add a,b
        jp YL3_P0_R5
YL3_S1_5:
        add a,b
        jp YL3_P0_R6
YL3_S1_6:
        add a,b
        jp YL3_P0_R7
YL3_S1_7:
        add a,b
        jp YL3_P0_R8
YL3_P0_R0:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YL3_S0_0
YL3_P0_R1:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_S0_1
YL3_P0_R2:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YL3_S0_2
YL3_P0_R3:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_S0_3
YL3_P0_R4:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YL3_S0_4
YL3_P0_R5:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_S0_5
YL3_P0_R6:
        set 1,(hl)
        set 3,h
        sub c
        jr c,YL3_S0_6
YL3_P0_R7:
        set 1,(hl)
        add hl,sp
        sub c
        jr c,YL3_S0_7
YL3_P0_R8:
        dec ixl
        jp nz,YL3_P0_R0
        ld de,YL3_T0_E0
        add iy,de
        ld de,#0800
        jp (iy)
YL3_S0_0:
        add a,b
        dec hl
        jp YL3_P1_R1
YL3_S0_1:
        add a,b
        dec hl
        jp YL3_P1_R2
YL3_S0_2:
        add a,b
        dec hl
        jp YL3_P1_R3
YL3_S0_3:
        add a,b
        dec hl
        jp YL3_P1_R4
YL3_S0_4:
        add a,b
        dec hl
        jp YL3_P1_R5
YL3_S0_5:
        add a,b
        dec hl
        jp YL3_P1_R6
YL3_S0_6:
        add a,b
        dec hl
        jp YL3_P1_R7
YL3_S0_7:
        add a,b
        dec hl
        jp YL3_P1_R8
YL3_T1_E0:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_0
YL3_T1_E1:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_1
YL3_T1_E2:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_2
YL3_T1_E3:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_3
YL3_T1_E4:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_4
YL3_T1_E5:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_5
YL3_T1_E6:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_6
YL3_T1_E7:
        set 0,(hl)
        add hl,de
        sub c
        jr c,YL3_TS1_7
YL3_T1_E8:
        jp LINEDONE
YL3_TS1_0:
        add a,b
        jp YL3_T0_E1
YL3_TS1_1:
        add a,b
        jp YL3_T0_E2
YL3_TS1_2:
        add a,b
        jp YL3_T0_E3
YL3_TS1_3:
        add a,b
        jp YL3_T0_E4
YL3_TS1_4:
        add a,b
        jp YL3_T0_E5
YL3_TS1_5:
        add a,b
        jp YL3_T0_E6
YL3_TS1_6:
        add a,b
        jp YL3_T0_E7
YL3_TS1_7:
        add a,b
        jp YL3_T0_E8
YL3_T0_E0:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_0
YL3_T0_E1:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_1
YL3_T0_E2:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_2
YL3_T0_E3:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_3
YL3_T0_E4:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_4
YL3_T0_E5:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_5
YL3_T0_E6:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_6
YL3_T0_E7:
        set 1,(hl)
        add hl,de
        sub c
        jr c,YL3_TS0_7
YL3_T0_E8:
        jp LINEDONE
YL3_TS0_0:
        add a,b
        dec hl
        jp YL3_T1_E1
YL3_TS0_1:
        add a,b
        dec hl
        jp YL3_T1_E2
YL3_TS0_2:
        add a,b
        dec hl
        jp YL3_T1_E3
YL3_TS0_3:
        add a,b
        dec hl
        jp YL3_T1_E4
YL3_TS0_4:
        add a,b
        dec hl
        jp YL3_T1_E5
YL3_TS0_5:
        add a,b
        dec hl
        jp YL3_T1_E6
YL3_TS0_6:
        add a,b
        dec hl
        jp YL3_T1_E7
YL3_TS0_7:
        add a,b
        dec hl
        jp YL3_T1_E8
LINES_END:

; ---- x-major entry tables (words): BENT by x0&7, TLOOP by x1&7, TDIR by (x0&7)*8+(x1&7)
XR0_BENT:
        dw XR0_E0,XR0_E1,XR0_E2,XR0_E3,XR0_E4,XR0_E5,XR0_E6,XR0_E7
XR0_TLOOP:
        dw XR0_T0_E6,XR0_T1_E6,XR0_T0_E4,XR0_T1_E4,XR0_T0_E2,XR0_T1_E2,XR0_T0_E0,XR0_T1_E0
XR0_TDIR:
        dw XR0_T0_E6,XR0_T1_E6,XR0_T0_E4,XR0_T1_E4,XR0_T0_E2,XR0_T1_E2,XR0_T0_E0,XR0_T1_E0
        dw LINEDONE,XR0_T1_E7,XR0_T0_E5,XR0_T1_E5,XR0_T0_E3,XR0_T1_E3,XR0_T0_E1,XR0_T1_E1
        dw LINEDONE,LINEDONE,XR0_T0_E6,XR0_T1_E6,XR0_T0_E4,XR0_T1_E4,XR0_T0_E2,XR0_T1_E2
        dw LINEDONE,LINEDONE,LINEDONE,XR0_T1_E7,XR0_T0_E5,XR0_T1_E5,XR0_T0_E3,XR0_T1_E3
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR0_T0_E6,XR0_T1_E6,XR0_T0_E4,XR0_T1_E4
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR0_T1_E7,XR0_T0_E5,XR0_T1_E5
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR0_T0_E6,XR0_T1_E6
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR0_T1_E7
XR1_BENT:
        dw XR1_E0,XR1_E1,XR1_E2,XR1_E3,XR1_E4,XR1_E5,XR1_E6,XR1_E7
XR1_TLOOP:
        dw XR1_T0_E6,XR1_T1_E6,XR1_T0_E4,XR1_T1_E4,XR1_T0_E2,XR1_T1_E2,XR1_T0_E0,XR1_T1_E0
XR1_TDIR:
        dw XR1_T0_E6,XR1_T1_E6,XR1_T0_E4,XR1_T1_E4,XR1_T0_E2,XR1_T1_E2,XR1_T0_E0,XR1_T1_E0
        dw LINEDONE,XR1_T1_E7,XR1_T0_E5,XR1_T1_E5,XR1_T0_E3,XR1_T1_E3,XR1_T0_E1,XR1_T1_E1
        dw LINEDONE,LINEDONE,XR1_T0_E6,XR1_T1_E6,XR1_T0_E4,XR1_T1_E4,XR1_T0_E2,XR1_T1_E2
        dw LINEDONE,LINEDONE,LINEDONE,XR1_T1_E7,XR1_T0_E5,XR1_T1_E5,XR1_T0_E3,XR1_T1_E3
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR1_T0_E6,XR1_T1_E6,XR1_T0_E4,XR1_T1_E4
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR1_T1_E7,XR1_T0_E5,XR1_T1_E5
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR1_T0_E6,XR1_T1_E6
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR1_T1_E7
XR2_BENT:
        dw XR2_E0,XR2_E1,XR2_E2,XR2_E3,XR2_E4,XR2_E5,XR2_E6,XR2_E7
XR2_TLOOP:
        dw XR2_T0_E6,XR2_T1_E6,XR2_T0_E4,XR2_T1_E4,XR2_T0_E2,XR2_T1_E2,XR2_T0_E0,XR2_T1_E0
XR2_TDIR:
        dw XR2_T0_E6,XR2_T1_E6,XR2_T0_E4,XR2_T1_E4,XR2_T0_E2,XR2_T1_E2,XR2_T0_E0,XR2_T1_E0
        dw LINEDONE,XR2_T1_E7,XR2_T0_E5,XR2_T1_E5,XR2_T0_E3,XR2_T1_E3,XR2_T0_E1,XR2_T1_E1
        dw LINEDONE,LINEDONE,XR2_T0_E6,XR2_T1_E6,XR2_T0_E4,XR2_T1_E4,XR2_T0_E2,XR2_T1_E2
        dw LINEDONE,LINEDONE,LINEDONE,XR2_T1_E7,XR2_T0_E5,XR2_T1_E5,XR2_T0_E3,XR2_T1_E3
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR2_T0_E6,XR2_T1_E6,XR2_T0_E4,XR2_T1_E4
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR2_T1_E7,XR2_T0_E5,XR2_T1_E5
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR2_T0_E6,XR2_T1_E6
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR2_T1_E7
XR3_BENT:
        dw XR3_E0,XR3_E1,XR3_E2,XR3_E3,XR3_E4,XR3_E5,XR3_E6,XR3_E7
XR3_TLOOP:
        dw XR3_T0_E6,XR3_T1_E6,XR3_T0_E4,XR3_T1_E4,XR3_T0_E2,XR3_T1_E2,XR3_T0_E0,XR3_T1_E0
XR3_TDIR:
        dw XR3_T0_E6,XR3_T1_E6,XR3_T0_E4,XR3_T1_E4,XR3_T0_E2,XR3_T1_E2,XR3_T0_E0,XR3_T1_E0
        dw LINEDONE,XR3_T1_E7,XR3_T0_E5,XR3_T1_E5,XR3_T0_E3,XR3_T1_E3,XR3_T0_E1,XR3_T1_E1
        dw LINEDONE,LINEDONE,XR3_T0_E6,XR3_T1_E6,XR3_T0_E4,XR3_T1_E4,XR3_T0_E2,XR3_T1_E2
        dw LINEDONE,LINEDONE,LINEDONE,XR3_T1_E7,XR3_T0_E5,XR3_T1_E5,XR3_T0_E3,XR3_T1_E3
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR3_T0_E6,XR3_T1_E6,XR3_T0_E4,XR3_T1_E4
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR3_T1_E7,XR3_T0_E5,XR3_T1_E5
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR3_T0_E6,XR3_T1_E6
        dw LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,LINEDONE,XR3_T1_E7
; ---- y-major entry tables (words): 16 body entries, then 16 direct tail entries
YR0_TAB:
        dw YR0_P0_R0,YR0_P1_R0,YR0_P0_R1,YR0_P1_R1,YR0_P0_R2,YR0_P1_R2,YR0_P0_R3,YR0_P1_R3
        dw YR0_P0_R4,YR0_P1_R4,YR0_P0_R5,YR0_P1_R5,YR0_P0_R6,YR0_P1_R6,YR0_P0_R7,YR0_P1_R7
        dw YR0_T0_E7,YR0_T1_E7,YR0_T0_E6,YR0_T1_E6,YR0_T0_E5,YR0_T1_E5,YR0_T0_E4,YR0_T1_E4
        dw YR0_T0_E3,YR0_T1_E3,YR0_T0_E2,YR0_T1_E2,YR0_T0_E1,YR0_T1_E1,YR0_T0_E0,YR0_T1_E0
YL0_TAB:
        dw YL0_P0_R0,YL0_P1_R0,YL0_P0_R1,YL0_P1_R1,YL0_P0_R2,YL0_P1_R2,YL0_P0_R3,YL0_P1_R3
        dw YL0_P0_R4,YL0_P1_R4,YL0_P0_R5,YL0_P1_R5,YL0_P0_R6,YL0_P1_R6,YL0_P0_R7,YL0_P1_R7
        dw YL0_T0_E7,YL0_T1_E7,YL0_T0_E6,YL0_T1_E6,YL0_T0_E5,YL0_T1_E5,YL0_T0_E4,YL0_T1_E4
        dw YL0_T0_E3,YL0_T1_E3,YL0_T0_E2,YL0_T1_E2,YL0_T0_E1,YL0_T1_E1,YL0_T0_E0,YL0_T1_E0
YR1_TAB:
        dw YR1_P0_R0,YR1_P1_R0,YR1_P0_R1,YR1_P1_R1,YR1_P0_R2,YR1_P1_R2,YR1_P0_R3,YR1_P1_R3
        dw YR1_P0_R4,YR1_P1_R4,YR1_P0_R5,YR1_P1_R5,YR1_P0_R6,YR1_P1_R6,YR1_P0_R7,YR1_P1_R7
        dw YR1_T0_E7,YR1_T1_E7,YR1_T0_E6,YR1_T1_E6,YR1_T0_E5,YR1_T1_E5,YR1_T0_E4,YR1_T1_E4
        dw YR1_T0_E3,YR1_T1_E3,YR1_T0_E2,YR1_T1_E2,YR1_T0_E1,YR1_T1_E1,YR1_T0_E0,YR1_T1_E0
YL1_TAB:
        dw YL1_P0_R0,YL1_P1_R0,YL1_P0_R1,YL1_P1_R1,YL1_P0_R2,YL1_P1_R2,YL1_P0_R3,YL1_P1_R3
        dw YL1_P0_R4,YL1_P1_R4,YL1_P0_R5,YL1_P1_R5,YL1_P0_R6,YL1_P1_R6,YL1_P0_R7,YL1_P1_R7
        dw YL1_T0_E7,YL1_T1_E7,YL1_T0_E6,YL1_T1_E6,YL1_T0_E5,YL1_T1_E5,YL1_T0_E4,YL1_T1_E4
        dw YL1_T0_E3,YL1_T1_E3,YL1_T0_E2,YL1_T1_E2,YL1_T0_E1,YL1_T1_E1,YL1_T0_E0,YL1_T1_E0
YR2_TAB:
        dw YR2_P0_R0,YR2_P1_R0,YR2_P0_R1,YR2_P1_R1,YR2_P0_R2,YR2_P1_R2,YR2_P0_R3,YR2_P1_R3
        dw YR2_P0_R4,YR2_P1_R4,YR2_P0_R5,YR2_P1_R5,YR2_P0_R6,YR2_P1_R6,YR2_P0_R7,YR2_P1_R7
        dw YR2_T0_E7,YR2_T1_E7,YR2_T0_E6,YR2_T1_E6,YR2_T0_E5,YR2_T1_E5,YR2_T0_E4,YR2_T1_E4
        dw YR2_T0_E3,YR2_T1_E3,YR2_T0_E2,YR2_T1_E2,YR2_T0_E1,YR2_T1_E1,YR2_T0_E0,YR2_T1_E0
YL2_TAB:
        dw YL2_P0_R0,YL2_P1_R0,YL2_P0_R1,YL2_P1_R1,YL2_P0_R2,YL2_P1_R2,YL2_P0_R3,YL2_P1_R3
        dw YL2_P0_R4,YL2_P1_R4,YL2_P0_R5,YL2_P1_R5,YL2_P0_R6,YL2_P1_R6,YL2_P0_R7,YL2_P1_R7
        dw YL2_T0_E7,YL2_T1_E7,YL2_T0_E6,YL2_T1_E6,YL2_T0_E5,YL2_T1_E5,YL2_T0_E4,YL2_T1_E4
        dw YL2_T0_E3,YL2_T1_E3,YL2_T0_E2,YL2_T1_E2,YL2_T0_E1,YL2_T1_E1,YL2_T0_E0,YL2_T1_E0
YR3_TAB:
        dw YR3_P0_R0,YR3_P1_R0,YR3_P0_R1,YR3_P1_R1,YR3_P0_R2,YR3_P1_R2,YR3_P0_R3,YR3_P1_R3
        dw YR3_P0_R4,YR3_P1_R4,YR3_P0_R5,YR3_P1_R5,YR3_P0_R6,YR3_P1_R6,YR3_P0_R7,YR3_P1_R7
        dw YR3_T0_E7,YR3_T1_E7,YR3_T0_E6,YR3_T1_E6,YR3_T0_E5,YR3_T1_E5,YR3_T0_E4,YR3_T1_E4
        dw YR3_T0_E3,YR3_T1_E3,YR3_T0_E2,YR3_T1_E2,YR3_T0_E1,YR3_T1_E1,YR3_T0_E0,YR3_T1_E0
YL3_TAB:
        dw YL3_P0_R0,YL3_P1_R0,YL3_P0_R1,YL3_P1_R1,YL3_P0_R2,YL3_P1_R2,YL3_P0_R3,YL3_P1_R3
        dw YL3_P0_R4,YL3_P1_R4,YL3_P0_R5,YL3_P1_R5,YL3_P0_R6,YL3_P1_R6,YL3_P0_R7,YL3_P1_R7
        dw YL3_T0_E7,YL3_T1_E7,YL3_T0_E6,YL3_T1_E6,YL3_T0_E5,YL3_T1_E5,YL3_T0_E4,YL3_T1_E4
        dw YL3_T0_E3,YL3_T1_E3,YL3_T0_E2,YL3_T1_E2,YL3_T0_E1,YL3_T1_E1,YL3_T0_E0,YL3_T1_E0
; ---- per plane: XR BENT, TLOOP, TDIR, TJ+1, YR_TAB, YL_TAB
PLANES:
        dw XR0_BENT,XR0_TLOOP,XR0_TDIR,XR0_TJ+1,YR0_TAB,YL0_TAB
        dw XR1_BENT,XR1_TLOOP,XR1_TDIR,XR1_TJ+1,YR1_TAB,YL1_TAB
        dw XR2_BENT,XR2_TLOOP,XR2_TDIR,XR2_TJ+1,YR2_TAB,YL2_TAB
        dw XR3_BENT,XR3_TLOOP,XR3_TDIR,XR3_TJ+1,YR3_TAB,YL3_TAB
