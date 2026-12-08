*-----------------------------------------------------------
* SYSTEM VARIABLES
*-----------------------------------------------------------

; --- KEYBOARD RELATED VARIABLES ----------------------------------------------
KBDVAL      DS.B    1                       ; KEY PRESSED=1 [KEY STATE]
KBDEDGE     DS.B    1                       ; KEY CHANGED=1 [KEY EDGE]
            ;DS.W 0 ; POR SI ACASO
            
; --- TIMED INTERRUPT RELATED VARIABLES ----------------------------------------------

SCRINTCT    DS.B    1  ;INTERRUPT COUNTER
            DS.W    0 ;POR SI ACASO




*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
