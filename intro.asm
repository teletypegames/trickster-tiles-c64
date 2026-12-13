; -----------------------------------------------------------
; intro.asm - boot screen ported from rabbitc64: giant TTG
; letters built from 8x8 bitmaps with a color wash running
; down them, TELETYPE GAMES / PRESENTS below; advances to the
; title screen after a few seconds or on fire
; -----------------------------------------------------------

INTRO_LROW = 3           ; top cell row of the giant letters
INTRO_TIME = 250         ; frames before it advances on its own

TTG_INTRO_INK      = CYAN
TTG_INTRO_PRESENTS = CYAN
TTG_INTRO_WASH     = introwash
TTG_INTRO_POST_CLEAR = 1
!macro ttg_intro_post_clear {
    jsr gfx_colors
}
!macro ttg_intro_next {
    +fadeto title_init
}

!source "lib/acmelib/ttg/screens/intro.asm"

; ---- 8x8 letter bitmaps (assets_src/*.aseprite, exported by WarpEngine Paint) ----
!source "gfx/glyph_t.asm"
!source "gfx/glyph_g.asm"

; deep blue - cyan - white (colors 0-7: multicolor mode is on)
introwash:
    !byte BLUE, BLUE, BLUE, CYAN, CYAN, WHITE, WHITE, CYAN
    !byte CYAN, BLUE, BLUE, BLUE, BLUE, BLUE, BLUE, BLUE

; ---- intro variables ----
introt:    !byte 0       ; frames left before auto-advancing
