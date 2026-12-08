*-----------------------------------------------------------
* PACMAN
*-----------------------------------------------------------
PACINIT:
; INITIALITZE PACMAN
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    JSR PACMAN_fLOAD
    RTS

PACUPD:
; UPDATES THE PACMAN COORDS - READS KEYBOARD
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; 3 -> DOWN
; 2 -> RIGHT
; 1 -> UP
; 0 -> LEFT
; -----------------------------------------------------------------------------
    MOVEM.L D0-D7,-(A7) ; D0-D7 -> stack
    CLR.L D0
    MOVE.B (KBDVAL),D0
    BTST #0,D0
    BNE .PAC_LEFT
    BTST #1,D0
    BNE .PAC_UP
    BTST #2,D0
    BNE .PAC_RIGHT
    BTST #3,D0
    BNE .PAC_DOWN
    BRA .GRIDUPD
.END    
    MOVEM.L (A7)+,D0-D7 ; stack -> D0-D7
    RTS
.PAC_LEFT
    MOVE.W (PACMAN_x),D1
    SUBQ.W #1,D1
    MOVE.W D1,(PACMAN_x)
    MOVE.W #0,(PACORIEN)
    BRA .GRIDUPD
.PAC_RIGHT
    MOVE.W (PACMAN_x),D1
    ADDQ.W #1,D1
    MOVE.W D1,(PACMAN_x)
    MOVE.W #2,(PACORIEN)
    BRA .GRIDUPD
.PAC_UP
    MOVE.W (PACMAN_y),D1
    SUBQ.W #1,D1
    MOVE.W D1,(PACMAN_y)
    MOVE.W #1,(PACORIEN)
    BRA .GRIDUPD
.PAC_DOWN
    MOVE.W (PACMAN_y),D1
    ADDQ.W #1,D1
    MOVE.W D1,(PACMAN_y)
    MOVE.W #3,(PACORIEN)
    BRA .GRIDUPD

.GRIDUPD    ;CALCULAR EN QUÉ CUADRADO ESTAMOS (necesario para comer posteriormente)
            ; se hace con la y/x previamente ajustada según la orientación del pacman
            CLR.L D0
            
            ;PARA LA X
            ;MOVE.W (PACMAN_x),D0 ; [D0] <- (DIVISOR)/[D0]
            MOVE.W (REAL_PACX),D0 
            SUBQ.W #2,D0 ;ajustar margen inicial de 2px
            DIVU.W (SQUAREW),D0 
            MOVE.W D0,(NSQUARES_X)
            LSR.L #8,D0
            LSR.L #8,D0
            MOVE.W D0,(PACREL_X)
            
            ;PARA LA Y
            MOVE.W (REAL_PACY),D0 
            DIVU.W (SQUAREH),D0 
            MOVE.W D0,(NSQUARES_Y)
            LSR.L #8,D0
            LSR.L #8,D0
            MOVE.W D0,(PACREL_Y)
            
            ; CALCULAR Nº DE CUADRADO 'REAL' Y PONERLO EN LA VARIABLE SQUARE_LOC
            MOVE.W (NSQUARES_X),D1
            MOVE.W (NSQUARES_Y),D2
            MULU.W #22,D2
            ADD.W  D2,D1 ; D2 + D1 -> D1
            MOVE.W D1,(SQUARE_LOC)
            
            BRA .END
   
    
PACPLOT:
; PLOTS THE PACMAN STATS (SCORE - i.e. number of circles eaten)
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    ;TEMP - DEBUGGING - PONER Nº DE CUADRADO POR TEXTO
    MOVEM.L D0-D3/A0-A1,-(A7)
            CLR.L D0
	        MOVE.B #81, D0
	        MOVE.L #$0000000, D1
	        TRAP   #15
            MOVE.W #17,D0
            
            ;IMPRIMIR SCORE
            LEA SCORE_TXT,A1
            MOVE.W (GAME_SCORE),D1
            TRAP #15
            
            ;HEMOS LLEGADO AL SCORE MAXIMO? (273)
            CMPI.W #272,(GAME_SCORE)
            BHI .GOOD_ENDING ; if higher
.ENDPLOT    MOVEM.L (A7)+,D0-D3/A0-A1
            RTS
            
.GOOD_ENDING    MOVE.W #0,(PAC_COLLISIONED)
                MOVE.W #1,(MENU_ENABLE)
                BRA .ENDPLOT


;-----------------------------------------------------------
; PACMAN COLLISIONS
; Check collisions with ghosts
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
;-----------------------------------------------------------
PAC_COLLISIONS: 
     JSR PAC_COLLISIONS_A
     JSR PAC_COLLISIONS_B
     JSR PAC_COLLISIONS_C
     RTS

;-----------------------------------------------------------
; COLLISION WITH GHOST 1 CHECK
;-----------------------------------------------------------        
PAC_COLLISIONS_A: 
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVEM.L d0-d2,-(A7)
    MOVE.W  (PACMAN_x),D0
    MOVE.W  (PACMAN_y),D1
    ; CHECK GHOST COLLISIONS
.CHKPAD     MOVE.W  (GHOST1_x),D2
            SUB.W   D0,D2
            BPL     .ISPOS
            NEG.W   D2
.ISPOS      CMP.W   #20,D2 ;ghostWidth=20, PacWidth=20 -> (20/2)+10=20
            BGT     .DONE
            MOVE.W  (GHOST1_y),D2
            SUB.W   D1,D2
            BPL     .ISPOS2
            NEG.W   D2
.ISPOS2     CMP.W   #20,D2
            BGT     .DONE
            
            ;GHOST COLLISION
            MOVE.W #1,(PAC_COLLISIONED)
            MOVE.W #1,(MENU_ENABLE)
            
.DONE   MOVEM.L (A7)+,d0-d2
        RTS

;-----------------------------------------------------------
; COLLISION WITH GHOST 2 CHECK
;-----------------------------------------------------------   
PAC_COLLISIONS_B: 
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVEM.L d0-d2,-(A7)
    MOVE.W  (PACMAN_x),D0
    MOVE.W  (PACMAN_y),D1
    ; CHECK GHOST COLLISIONS
.CHKPAD     MOVE.W  (GHOST2_x),D2
            SUB.W   D0,D2
            BPL     .ISPOS
            NEG.W   D2
.ISPOS      CMP.W   #20,D2 ;ghostWidth=20, PacWidth=20 -> (20/2)+10=20
            BGT     .DONE
            MOVE.W  (GHOST2_y),D2
            SUB.W   D1,D2
            BPL     .ISPOS2
            NEG.W   D2
.ISPOS2     CMP.W   #20,D2
            BGT     .DONE
            
            ;GHOST COLLISION
            MOVE.W #1,(PAC_COLLISIONED)
            MOVE.W #1,(MENU_ENABLE)
            
.DONE   MOVEM.L (A7)+,d0-d2
        RTS

;-----------------------------------------------------------
; COLLISION WITH GHOST 3 CHECK
;-----------------------------------------------------------   
PAC_COLLISIONS_C: 
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVEM.L d0-d2,-(A7)
    MOVE.W  (PACMAN_x),D0
    MOVE.W  (PACMAN_y),D1
    ; CHECK GHOST COLLISIONS
.CHKPAD     MOVE.W  (GHOST3_x),D2
            SUB.W   D0,D2
            BPL     .ISPOS
            NEG.W   D2
.ISPOS      CMP.W   #20,D2 ;ghostWidth=20, PacWidth=20 -> (20/2)+10=20
            BGT     .DONE
            MOVE.W  (GHOST3_y),D2
            SUB.W   D1,D2
            BPL     .ISPOS2
            NEG.W   D2
.ISPOS2     CMP.W   #20,D2
            BGT     .DONE
            
            ;GHOST COLLISION
            MOVE.W #1,(PAC_COLLISIONED)
            MOVE.W #1,(MENU_ENABLE)
            
.DONE   MOVEM.L (A7)+,d0-d2
        RTS

;-----------------------------------------------------------
; DRAW PACMAN (ALL ORIENTATIONS)
; Draws PACMAN based on PACORIEN variable
; also updates ''real'' pacX/pacY
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
;-----------------------------------------------------------
PACPLOT_ORIENTED: ; PACMAN PLOT 
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVEM.L D0-D7/A0-A1,-(A7)
    
    move.w (PACMAN_x),d7
    move.w (PACMAN_y),d6
    
    MOVE.W (PACORIEN),D5
    CMPI.W #0,D5
    BEQ .LEFT_INIT
    CMPI.W #1,D5
    BEQ .UPPER_INIT
    CMPI.W #3,D5
    BEQ .DOWN_INIT

    ; Para todos los casos, suponemos imagen de 20*20
    
            ; Initialize loop variables (RIGHT ORIENTATION) ****
.RIGHT_INIT move.w d6, d2          ; Y COORD DECIDES END
            move.w d7, d3          ; X coordinate
            add.w #19, d6          ; Y coordinate adjustment
            
            ;TEST
            MOVE.W (PACMAN_x),(REAL_PACX)
            ;ADD.W #20,(REAL_PACX)
            ADD.W #10,(REAL_PACX)
            MOVE.W (PACMAN_y),(REAL_PACY)
            BRA .do_start
            ; **************************************************
    
            ; Initialize loop variables (LEFT ORIENTATION) ****
.LEFT_INIT  add.w #19,d7           ; X coordinate adjustment
            move.w d6, d2          ; Y COORD DECIDES END
            move.w d7, d3          ; X coordinate
            add.w #19, d6          ; Y coordinate adjustment
            
            ;TEST
            MOVE.W (PACMAN_x),(REAL_PACX)
            ;SUB.W #6,(REAL_PACX)
            add.W #4,(REAL_PACX)
            MOVE.W (PACMAN_y),(REAL_PACY)
            BRA .do_start
            ; *************************************************
            
            ; Initialize loop variables (DOWNWARDS ORIENTATION) **** 
.DOWN_INIT  move.w d7, d3          ; X COORD DECIDES END
            add.w #19,d3           ; X coordinate adjustment [REVISAR ?]
            move.w d6, d2          ; Y coordinate
            
            ;TEST
            MOVE.W (PACMAN_x),(REAL_PACX)
            MOVE.W (PACMAN_y),(REAL_PACY)
            ;ADD.W #20,(REAL_PACY)
            ADD.W #10,(REAL_PACY)
            BRA .do_start
            ; *******************************************************
        
            ; Initialize loop variables (UPWARDS ORIENTATION) **** 
.UPPER_INIT move.w d7, d3          ; X COORD DECIDES END
            add.w #19,d7           ; X coordinate adjustment
            add.w #19,d6    ; **** ADJUST Y (EMPEZAR DESDE ABAJO)
            move.w d6, d2          ; Y coordinate
            
            ;TEST
            MOVE.W (PACMAN_x),(REAL_PACX)
            MOVE.W (PACMAN_y),(REAL_PACY)
            ;SUB.W #6,(REAL_PACY)
            add.W #4,(REAL_PACY)
            ; *****************************************************
.do_start:        
    lea PAC_buffer,a0
    
    ;para la primera linea, y para compensar la Y, considerremos que no es una nueva linea
    move.b (a0)+, d1
    BRA .do_draw

.draw_loop:
    ; Read first byte and check control bits ($00 cont, $01 new line)
    move.b (a0)+, d1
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

    ;Comprobamos de nuevo D5 para saber por donde continuar
    CMPI.W #0,D5
    BEQ .if_left
    CMPI.W #1,D5
    BEQ .if_up
    CMPI.W #3,D5
    BEQ .if_down
    
.if_right
    ; Increment X for continuation (RIGHT) *******
    addq #1, d3
    BRA .continue_loop
    ; ********************************************
.if_left    
    ; DECREMENT X for continuation (LEFT) *******
    subq #1,d3
    BRA .continue_loop
    ; ********************************************
.if_down    
    ; Increment Y for continuation (DOWN) *******
    addq #1, d2
    BRA .continue_loop
    ; ********************************************
.if_up    
    ; DECREMENT Y for continuation (UP) *******
    subq #1,d2
    BRA .continue_loop
    ; ********************************************

.new_line:
    ;Comprobamos de nuevo D5 para saber por donde continuar
    CMPI.W #1,D5
    BEQ .newL_U
    CMPI.W #3,D5
    BEQ .newL_D

.newL_RL    
    ; Reset X, increment Y for new line (RIGHT AND LEFT) ************
    move.w d7, d3 ; X=origin X
    addq #1, d2 ; Y=Y+1
    BRA .do_draw
    ; **********************************************
.newL_D     
    ; Reset Y, decrement X for new line (DOWN) ************
    move.w d6,d2 ; Y=origin Y
    subq #1,d3 ; X=X-1
    BRA .do_draw
    ; **********************************************
.newL_U     
    ; Reset Y, increment X for new line (UP) ************
    move.w d6,d2 ; Y=origin Y
    addq #1,d3 ; X=X+1
    BRA .do_draw
    ; **********************************************

.continue_loop:
    ;Comprobamos de nuevo D5 para saber por donde continuar
    CMPI.W #1,D5
    BEQ .endCHK_DU
    CMPI.W #3,D5
    BEQ .endCHK_DU
.endCHK_RL
    ; Check if reached end of image (vertically - RIGHT AND LEFT) *******************
    CMP.W d6, d2 ; COMPARE EXPECTED Y WITH ACTUAL Y (D2)
    BNE .draw_loop
    BRA .end_subroutine
    ; **************************************************************
.endCHK_DU    
    ; Check if reached end of image (vertically - DOWN AND UP) *******************
    CMP.W d7,d3 ; COMPARE EXPECTED X WITH ACTUAL X (D2)
    BNE .draw_loop
    BRA .end_subroutine
    ; **************************************************************

.end_subroutine: ; RECUPERAR REGISTROS ORIGINALES
    MOVEM.L (A7)+,D0-D7/A0-A1
    RTS



*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
