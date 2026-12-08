*-----------------------------------------------------------
* Title      : PACMAN-MAIN
*-----------------------------------------------------------
        ORG    $1000
    
        INCLUDE "CONST.X68"
        INCLUDE "SYSCONST.X68"
        INCLUDE "SYSTEM.X68"
        INCLUDE "MAP.X68"
        INCLUDE "PACMAN.X68"
        INCLUDE "GHOSTS.X68"
        INCLUDE "MENU.X68"

START: 
; --- INITIALIZATION ------------------------------------------------------------
    ORI.W #$0700,SR ;INTERRUPCIONS DESACTIVADES
    JSR SYSINIT
    
.MENU_LOOP 
    JSR MENUPLOT
    TRAP #1 ; READ INPUT
    CMPI.W #1,(MENU_ENABLE)
    BNE .do_start
    TRAP #0  ;UPDATE DOUBLE BUFFER
    BRA .MENU_LOOP  
    
.do_start   JSR PLAY_INTRO
            JSR PACINIT
            JSR GHOSTINIT
.LOOP:
; --- UPDATE --------------------------------------------------------------------
    
;READ INPUT DEVICES

    TRAP #1
    
;UPDATE GAME LOGIC

    JSR PACUPD
    JSR MAPUPD
    JSR GHOSTUPD
    JSR PAC_COLLISIONS
    ;....

; --- SYNC  ---------------------------------------------------------------------

.WINT   TST.B (SCRINTCT)
        BEQ .WINT
        CLR.B (SCRINTCT)
        
; --- PLOT/DRAW -----------------------------------------------------------------
    JSR MAPPLOT
    JSR PACPLOT ; imprime texto de score
    JSR PACPLOT_ORIENTED ; imprime el pacman
    JSR GHOSTPLOT ;imprime el fantasma
    ;...
    
    TRAP #0  ;UPDATE DOUBLE BUFFER
    CMPI.W #1,(MENU_ENABLE)
    BEQ .END_LOOP
    BRA .LOOP
    
.END_LOOP 
    JSR GAMEOVER_PLOT
    TRAP #0  ;UPDATE DOUBLE BUFFER
    BRA .END_LOOP
    
    SIMHALT
    
    INCLUDE "VARS.X68"
    INCLUDE "SYSVAR.X68"

            END    START




















*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
