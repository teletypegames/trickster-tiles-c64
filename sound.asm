; -----------------------------------------------------------
; sound.asm - single-voice SFX driver: each effect is a
; waveform + start pitch + per-frame pitch slide + duration,
; played on SID voice 1 (sustain 0, the decay shapes it);
; the original is silent, the effects are the port's own
; -----------------------------------------------------------

ACMELIB_SFX1_NOSHADOW = 1 ; no control register shadow
!source "lib/acmelib/core/c64/sfx1.asm"

; ---- effect tables:
; jump, die, vanish, trick, win, select, allwin ----
sfxfreq:  !byte $12, $30, $30, $38, $20, $20, $18
sfxslide: !byte $03, $fe, $00, $06, $02, $04, $01
sfxctrl:  !byte $41, $21, $81, $11, $11, $21, $41
sfxad:    !byte $07, $0a, $08, $06, $0a, $08, $0c
sfxdur:   !byte $08, $20, $0c, $06, $28, $0a, $50

!source "lib/acmelib/core/c64/sfx1_vars.asm"
