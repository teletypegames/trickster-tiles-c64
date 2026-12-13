; -----------------------------------------------------------
; common.asm - routines shared by the states: screen drawing,
; text printing, big block font, input
; (ported from thread-of-ariadne, trimmed to what this game needs)
; -----------------------------------------------------------

!source "lib/acmelib/core/common/cls.asm"

!source "lib/acmelib/core/common/print.asm"

!source "lib/acmelib/core/common/row_ptr.asm"

; ---- put char A with color pcolor at row X, column Y ----
put_char:
    pha
    jsr row_ptr
    pla
    sta (scrlo),y
    lda pcolor
    sta (collo),y
    rts

; ---- input ----
; joystick 1 shares the CIA port B lines the keyboard rows use,
; so before any key scan we note which rows the stick itself is
; grounding (jmask) and treat those rows as released - a held
; joystick 1 direction must not read as a phantom keypress

!source "lib/acmelib/core/c64/joy_wasd.asm"

; read joystick port 1 merged with return (fire),
; active-high bits in A and joyb2
read_joy2:
    lda #$ff             ; no column selected: port B = joystick 1
    sta CIA1_PA
    lda CIA1_PB
    eor #$ff
    and #$1f
    sta joyb2            ; joystick 1 bits
    sta jmask            ; ... which also ground the key rows below
    lda #$fe             ; return = fire: keyboard column 0, row bit 1
    sta CIA1_PA
    lda CIA1_PB
    ora jmask
    and #$02
    bne rk_noret
    lda joyb2
    ora #JOY_FIRE
    sta joyb2
rk_noret:
    lda #$ff
    sta CIA1_PA
    lda joyb2
    rts

; both joysticks and the keys in one byte: one player, either
; port (test builds read the script instead)
read_input:
!ifdef SCRIPT {
    lda scr_j1
    sta joyall
    rts
}
    jsr read_joy
    jsr read_joy2
    ora joyb
    sta joyall
    rts

ACMELIB_START_READ = 1   ; one player, either port
!macro acmelib_start_read {
    jsr read_input
    and #JOY_FIRE
}
!source "lib/acmelib/core/common/start_edge.asm"

; ---- print the decimal value A (0-99) at prow/pcol with
; pcolor; the column after the last digit is left in pcol ----
print_num:
    ldx #0
pn_tens:
    cmp #10
    bcc pn_ones
    sbc #10              ; carry set: no borrow
    inx
    jmp pn_tens
pn_ones:
    sta rtmp
    txa
    beq pn_single
    ora #$30             ; screen code of '0'..'9'
    jsr pn_put
pn_single:
    lda rtmp
    ora #$30
pn_put:
    pha
    ldx prow
    jsr row_ptr
    ldy pcol
    pla
    sta (scrlo),y
    lda pcolor
    sta (collo),y
    inc pcol
    rts

; ---- print a zero-terminated text (txtlo/hi) at prow/pcol;
; pcol ends after it ----
print_z:
    ldx prow
    jsr row_ptr
    ldy #0
pz_loop:
    lda (txtlo),y
    beq pz_done
    sty rtmp
    pha
    tya
    clc
    adc pcol
    tay
    pla
    sta (scrlo),y
    lda pcolor
    sta (collo),y
    ldy rtmp
    iny
    jmp pz_loop
pz_done:
    tya
    clc
    adc pcol
    sta pcol
    rts

ACMELIB_BIG_ROWPTR = 1   ; the row pointers through row_ptr
!source "lib/acmelib/core/common/big.asm"

; ---- recolor the solid blocks of char rows X..X+4 with the
; wash ramp (washphase + row picks the color) ----
wash_rows:
    stx g8row
    txa
    clc
    adc #5
    sta g8end
wr_row:
    ldx g8row
    jsr row_ptr
    lda washphase
    lsr                  ; half speed keeps the shimmer gentle
    sec
    sbc g8row
    and #15
    tax
    lda washtbl,x
    sta rtmp
    ldy #39
wr_col:
    lda (scrlo),y
    cmp #$a0             ; only touch the letter blocks
    bne wr_skip
    lda rtmp
    sta (collo),y
wr_skip:
    dey
    bpl wr_col
    inc g8row
    lda g8row
    cmp g8end
    bne wr_row
    rts

; ---- shared tables ----

!source "lib/acmelib/core/common/mul40.asm"

; 3x5 block font for the big titles (5 bytes per glyph,
; low 3 bits used, MSB side = left)
bigglyphs:
    !byte 0, 0, 0, 0, 0          ;  0 space
    !byte 2, 5, 7, 5, 5          ;  1 A
    !byte 3, 4, 4, 4, 3          ;  2 C
    !byte 6, 5, 5, 5, 6          ;  3 D
    !byte 7, 4, 6, 4, 7          ;  4 E
    !byte 7, 4, 6, 4, 4          ;  5 F
    !byte 7, 2, 2, 2, 7          ;  6 I
    !byte 4, 4, 4, 4, 7          ;  7 L
    !byte 5, 7, 7, 5, 5          ;  8 M
    !byte 6, 5, 5, 5, 5          ;  9 N
    !byte 7, 5, 5, 5, 7          ; 10 O
    !byte 6, 5, 6, 4, 4          ; 11 P
    !byte 6, 5, 6, 5, 5          ; 12 R
    !byte 3, 4, 2, 1, 6          ; 13 S
    !byte 7, 2, 2, 2, 2          ; 14 T
    !byte 5, 5, 2, 2, 2          ; 15 Y
    !byte 3, 4, 5, 5, 7          ; 16 G
    !byte 6, 5, 6, 5, 6          ; 17 B
    !byte 5, 5, 5, 5, 2          ; 18 V
    !byte 5, 5, 7, 5, 5          ; 19 H
    !byte 5, 5, 5, 5, 7          ; 20 U
    !byte 5, 5, 7, 7, 5          ; 21 W
    !byte 5, 5, 6, 5, 5          ; 22 K

bigmap:                  ; screen code (a=1..z=26) -> glyph index
    !byte  0             ; (unused)
    !byte  1, 17,  2,  3,  4,  5, 16, 19,  6,  0   ; a-j
    !byte 22,  7,  8,  9, 10, 11,  0, 12, 13, 14   ; k-t
    !byte 20, 18, 21,  0, 15,  0                   ; u-z

; the gold wash: a white glint runs down the yellow letters
; (colors 0-7 only: multicolor mode is on)
washtbl:
    !byte YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, WHITE, WHITE
    !byte YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW

; ---- shared texts (screen codes) ----
txt_ttgname: !scr "teletype games"
txt_presents:!scr "presents"

; ---- shared variables ----
framectr:  !byte 0       ; frame counter, incremented by the main loop
washphase: !byte 0       ; wash offset on the big letters
fheld:     !byte 0       ; fire edge detection state
joyb:      !byte 0       ; port 2 + keys from read_joy
joyb2:     !byte 0       ; port 1 + return from read_joy2
joyall:    !byte 0       ; both merged, from read_input
jmask:     !byte 0       ; key rows grounded by joystick 1 this scan
prow:      !byte 0       ; print routines: row, column, color, length
pcol:      !byte 0
pcolor:    !byte 0
plen:      !byte 0
bigrow:    !byte 0       ; draw_big: row, column, color, length
bigcol:    !byte 0
bigcolor:  !byte 0
biglen:    !byte 0
bigi:      !byte 0       ; draw_big internals
glyphbase: !byte 0
charx:     !byte 0
rowidx:    !byte 0
bitcnt:    !byte 0
curbits:   !byte 0
g8row:     !byte 0       ; wash / glyph internals
g8end:     !byte 0
g8col:     !byte 0
rtmp:      !byte 0       ; scratch
rtmp2:     !byte 0
