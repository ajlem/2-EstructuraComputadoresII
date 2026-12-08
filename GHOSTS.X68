*-----------------------------------------------------------
* GHOSTS
*-----------------------------------------------------------
GHOSTINIT
; INITIALITZE GHOST
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    MOVE.W #9,(GHOST1_x)
    MOVE.W #426,(GHOST1_y)
    MOVE.W #1,(GHOST1_PATHN)
    RTS

GHOSTUPD
; UPDATES THE GHOSTS
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    JSR GHOSTUPD_A
    JSR GHOSTUPD_B
    JSR GHOSTUPD_C
    RTS

GHOSTUPD_A
; UPDATES THE GHOST 1
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    MOVEM.L D0-D7,-(A7)
            CLR.L D1
            ;MOVE.W (GHOST1_PATHN),D1
            CMPI.W #1,(GHOST1_PATHN)
            BEQ .FIRST_PATH
            CMPI.W #2,(GHOST1_PATHN)
            BEQ .SECOND_PATH
            CMPI.W #3,(GHOST1_PATHN)
            BEQ .THIRD_PATH
            CMPI.W #4,(GHOST1_PATHN)
            BEQ .FOURTH_PATH
            BRA .RETURN ; Por si acaso....
            
.FIRST_PATH     SUBQ.W #1,(GHOST1_y)
                CMPI.W #40,(GHOST1_y)
                BEQ .SETPATH2
                BRA .RETURN

.SECOND_PATH    ADDQ.W #1,(GHOST1_x)
                CMPI.W #609,(GHOST1_x)
                BEQ .SETPATH3
                BRA .RETURN

.THIRD_PATH     ADDQ.W #1,(GHOST1_y)
                CMPI.W #426,(GHOST1_y)
                BEQ .SETPATH4
                BRA .RETURN

.FOURTH_PATH    SUBQ.W #1,(GHOST1_x)
                CMPI.W #9,(GHOST1_x)
                BEQ .SETPATH1
                BRA .RETURN

                
.SETPATH1       MOVE.W #1,(GHOST1_PATHN)
                BRA .RETURN
.SETPATH2       MOVE.W #2,(GHOST1_PATHN)
                BRA .RETURN
.SETPATH3       MOVE.W #3,(GHOST1_PATHN)
                BRA .RETURN
.SETPATH4       MOVE.W #4,(GHOST1_PATHN)
                ;BRA .RETURN
            ;CMPI.W 
.RETURN     MOVEM.L (A7)+,D0-D7
            RTS
            
GHOSTUPD_B
; UPDATES THE GHOST 2
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    MOVEM.L D0-D7,-(A7)
            CLR.L D1
            CMPI.W #1,(GHOST2_PATHN)
            BEQ .FIRST_PATH
            CMPI.W #2,(GHOST2_PATHN)
            BEQ .SECOND_PATH
            BRA .RETURN ; Por si acaso....
            
.FIRST_PATH     ADDQ.W #1,(GHOST2_y)
                CMPI.W #392,(GHOST2_y)
                BEQ .SETPATH2
                BRA .RETURN

.SECOND_PATH    SUBQ.W #1,(GHOST2_y)
                CMPI.W #72,(GHOST2_y)
                BEQ .SETPATH1
                BRA .RETURN

                
.SETPATH1       MOVE.W #1,(GHOST2_PATHN)
                BRA .RETURN
.SETPATH2       MOVE.W #2,(GHOST2_PATHN)
.RETURN     MOVEM.L (A7)+,D0-D7
            RTS
            
GHOSTUPD_C
; UPDATES THE GHOST 3
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    MOVEM.L D0-D7,-(A7)
            CLR.L D1
            CMPI.W #1,(GHOST3_PATHN)
            BEQ .FIRST_PATH
            CMPI.W #2,(GHOST3_PATHN)
            BEQ .SECOND_PATH
            BRA .RETURN ; Por si acaso....
            
.FIRST_PATH     ADDQ.W #1,(GHOST3_x)
                CMPI.W #609,(GHOST3_x)
                BEQ .SETPATH2
                BRA .RETURN

.SECOND_PATH    SUBQ.W #1,(GHOST3_x)
                CMPI.W #9,(GHOST3_x)
                BEQ .SETPATH1
                BRA .RETURN

                
.SETPATH1       MOVE.W #1,(GHOST3_PATHN)
                BRA .RETURN
.SETPATH2       MOVE.W #2,(GHOST3_PATHN)
.RETURN     MOVEM.L (A7)+,D0-D7
            RTS
    
GHOSTPLOT
; PLOTS THE GHOST
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    move.w (GHOST1_x),d7
    move.w (GHOST1_y),d6
    JSR DO_GHOSTPLOT
    move.w (GHOST2_x),d7
    move.w (GHOST2_y),d6
    JSR DO_GHOSTPLOT
    move.w (GHOST3_x),d7
    move.w (GHOST3_y),d6
    JSR DO_GHOSTPLOT
    RTS


;-----------------------------------------------------------
; DRAW GHOST
; requires GHOST_X IN D7, GHOST_Y IN D6
;-----------------------------------------------------------
DO_GHOSTPLOT:
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVEM.L D0-D7/A0-A1,-(A7)
    
    ; Initialize loop variables
    ;move.w (GHOST1_x),d7
    ;move.w (GHOST1_y),d6
    move.w d6, d2          ; Y coordinate
    move.w d7, d3          ; X coordinate
    ; imagen de 20*20
    add.w #19, d6          ; Y coordinate
    lea GHOST_buffer,a0
    
    ;para la primera linea, y para compensar la Y, considerremos que no es una nueva linea
    move.b (a0)+, d1
    BRA .do_draw

.draw_loop:
    move.b (a0)+, d1       ; first byte
    
    ; Check if new line or continuation
    CMPI.B #1, d1
    BEQ .new_line

.do_draw:
    CLR.L D1
    move.b (a0)+, d1       ; Read blue value (8 bits)
    lsl.l #8, d1
    move.b (a0)+, d1       ; Read green value (8 bits)
    lsl.l #8, d1
    move.b (a0)+, d1       ; Read red value (8 bits)
    move.w #80, d0         ; Task number to set pen color
    TRAP #15

    ; Draw pixel
    move.l d3, d1          ; X coordinate (D3 -> D1)
    move.w #82, d0         ; Task number to draw pixel
    TRAP #15

    ; Increment X for continuation
    addq #1, d3
    BRA .continue_loop

.new_line:
    ; Reset X, increment Y for new line
    move.w d7, d3 ; X=X inicial
    addq #1, d2 ; Y=Y+1
    BRA .do_draw

.continue_loop:
    ; Check if reached end of image (vertically)
    CMP.W d6, d2 
    BNE .draw_loop
    BRA .end_subroutine

.end_subroutine:
    MOVEM.L (A7)+,D0-D7/A0-A1   
    RTS



*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
