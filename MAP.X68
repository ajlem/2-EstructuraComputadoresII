*-----------------------------------------------------------
* MAP
*-----------------------------------------------------------
MAPUPD:
; UPDATES THE MAP - EATING
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            MOVEM.L D0-D3/A0,-(A7)           
            MOVE.W (SQUARE_LOC),D1
            SUBA.L A0,A0 ; MÉTODO PARA HACER CLEAR DE A0
            CLR.L D0
            MOVE.L D1,A0
            MOVE.B MAP(A0),D3
            BTST #1,D3
            BNE .comer ; Solo comemos si no hemos comido ya
                       
.end        MOVEM.L (A7)+,D0-D3/A0
            RTS
                       
.comer      ANDI.B #$FD,D3 ; 11111 101 = $FD
            MOVE.B D3,MAP(A0)
            MOVE.W (GAME_SCORE),D2
            ADDQ #1,D2
            MOVE.W D2,(GAME_SCORE)
            BRA .end

MAPPLOT:
; PLOTS THE MAP
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    ;GUARDAR REGISTROS USADOS EN LA PILA 
    MOVEM.L D0-D7/A3,-(A7) ; D0-D7, A3 -> stack


    MOVE.L  #MAP,A3      ; Array MAP en A3

	; Task 81 - Set fill color (WHITE)
	MOVE.B #81, D0 
	MOVE.L #$00FFFFFF, D1   
	TRAP   #15             
	
	; Task 80 - Set pen color (WHITE)
	MOVE.B #80, D0 
	MOVE.L #$00FFFFFF, D1  
	TRAP   #15

	MOVE.B #87, D0      ; Draw rectangle 

	MOVE.W #0, D2      ; Upper Y, init Y=0
	
	; Loop vertical
	MOVE.W #14, D6          ; Initialize loop counter for (15 ROWS)
.VLOOP:
    MOVE.W #2, D1       ; Initialize Left X (2px margin)

    ; Loop horizontal
    MOVE.W #21, D5      ; Initialize loop counter for (22 COLUMNS)
    .HLOOP:
        MOVE.B  (A3)+,D7 
        .DRAW_HUPPER:
        BTST #2,D7 ; 
        BEQ .DRAW_FOODCIRCLE ; 
        
        ;UPPER LINE
        MOVE.W #87,D0
        MOVE.W D1, D3   ; Set Right X to Left X + 4
        ADD.W #32, D3

        MOVE.W D2, D4   ; Set Lower Y to Upper Y + 32
        ADD.W #4, D4
        
        TRAP   #15 ;DRAW (UPPER LINE)
        
        .DRAW_FOODCIRCLE:
        BTST #1,D7 ; 
        BEQ .DRAW_VLEFT ;
        
        ;FOOD
        MOVE.W #88,D0 ; Task 88 - Draw ELLPISE (~circle)
        ADD.W #15,D1
        ADD.W #15,D2
        
        MOVE.W D1, D3   ; Set Right X to Left X + 3
        ADD.W #3, D3

        MOVE.W D2, D4   ; Set Lower Y to Upper Y + 3
        ADD.W #3, D4
        
        TRAP   #15 ;DRAW (FOOD)
        
        ;compensar X,Y antes de volver a las lineas
        SUB.W #15,D1
        SUB.W #15,D2
        
        .DRAW_VLEFT:
        BTST #0,D7 ; 
        BEQ .CONT_GRIDDRAW 
        ;LEFT LINE
        MOVE.W #87,D0
        MOVE.W D1, D3   ; Set Right X to Left X + 4
        ADD.W #4, D3

        MOVE.W D2, D4   ; Set Lower Y to Upper Y + 32
        ADD.W #32, D4

        TRAP   #15 ;DRAW (LEFT LINE)

        .CONT_GRIDDRAW:
        ADD.W #30, D1   ; Move to the next square horizontally
        DBRA   D5, .HLOOP
		
	; fin loop horizontal

	ADD.W #32, D2       ; Move to the next row
	DBRA   D6, .VLOOP    
	
	; ... fin loop vertical
	
	; devolver registros usados
	MOVEM.L (A7)+,D0-D7/A3
	RTS







*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
