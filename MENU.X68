*-----------------------------------------------------------
* MENU THINGS
*-----------------------------------------------------------
MENUPLOT:
    MOVEM.L D0-D3/A0-A1,-(A7)
            CLR.L D0
	        MOVE.B #81, D0
	        MOVE.L #$0000000, D1  ; Set fill color to black
	        TRAP   #15 
            LEA .MENUTXT,A1
            MOVE.W #14,D0
            TRAP #15
            
            CLR.L D0
            MOVE.B (KBDVAL),D0
            BTST #3,D0
            BNE .ENDMENU
.ENDPLOT    MOVEM.L (A7)+,D0-D3/A0-A1
            RTS
.ENDMENU    MOVE.W #0,(MENU_ENABLE)
            BRA .ENDPLOT
.MENUTXT DC.B 'Press DOWN ARROW key to start',0
         DC.W 0


GAMEOVER_PLOT:
    MOVEM.L D0-D3/A0-A1,-(A7)
            CLR.L D0
	        MOVE.B #81, D0          ;Set fill color
	        MOVE.L #$0000000, D1   
	        TRAP   #15
	        CMPI.W #0,(PAC_COLLISIONED)
	        BEQ .LEA_WIN
            LEA .LOSTTXT,A1
            BRA .CONT
.LEA_WIN    LEA .WONTXT,A1
.CONT       MOVE.W (GAME_SCORE),D1
            MOVE.W #17,D0
            TRAP #15
    MOVEM.L (A7)+,D0-D3/A0-A1
    RTS
.LOSTTXT DC.B 'GAME OVER! YOU LOST... YOUR FINAL SCORE IS: ',0
.WONTXT DC.B 'CONGRATULATIONS! YOU WON! YOUR FINAL SCORE IS: ',0
         DC.W 0
               

PLAY_INTRO:
    MOVEM.L D0-D2/A1,-(A7)
            ; just in case, stop all sounds
            MOVE.B  #76,D0
            MOVE.L  #3,D2
            TRAP    #15
            
            LEA .INTRO_SOUND,A1 ; load sound
            MOVE.B  #70,D0
            TRAP    #15 ; PLAY SOUND
    MOVEM.L (A7)+,D0-D2/A1       
    RTS
.INTRO_SOUND     DC.B    'INTRO.wav',0

*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
