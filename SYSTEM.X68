SYSINIT
; INITIALIZES THE SYSTEM
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            MOVE.L #SCRPLOT,($80) ;INSTALL SCRPLOT IN TRAP #0 (HEX 80)
            MOVE.L #KBDUPD,($84) ;INSTALL SCRPLOT IN TRAP #1 (HEX 84)
            MOVE.L #SCRTIM,($64) ;INTERRUPCIÓ Nº 1 (SCRTIM) - $64 -> interrupcion indice 1
            
            JSR SCRINIT
            JSR KBDINIT
            
            MOVE.W SR,-(A7)
            ANDI.W  #$D8FF,(A7) ; SWITCH TO USER + enable interrupciones
            RTE

; =============================================================================
; SCREEN MANAGEMENT (SYSTEM CODE)
; =============================================================================

; -----------------------------------------------------------------------------
SCRINIT:
; INITIALIZES THE SCREEN, SCREEN-RELATED INTERRUPT AND VARS.

; INIT. SCREEN, SET SCREEN RESOLUTION, WINDOWED MODE, CLEAR SCREEN.
; ALSO, ENABLE DOBLE BUFFER
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - D0,D1,D2,D3 ****
; MODIFIES - NONE <-
; -----------------------------------------------------------------------------
            
            MOVEM.L D0-D1,-(A7)
            
            ; SET SCREEN RESOLUTION
            MOVE.L  #SCRWIDTH<<16|SCRHEIGH,D1
            MOVE.B  #33,D0
            TRAP    #15
            
            ;SET WINDOWED MODE
            MOVE.L  #1,D1
            TRAP    #15
            
            ; CLEAR SCREEN (VISIBLE BUFFER)
            MOVE.W  #$FF00,D1
            MOVE.B  #11,D0
            TRAP    #15
            
            ; ENABLE DOUBLE BUFFER
            MOVE.B  #17,D1
            MOVE.B  #92,D0
            TRAP    #15
            
            ;ENABLE TIMED INTERRUPT
            MOVE.B #32,D0
            MOVE.B #6,D1
            MOVE.B #$81,D2 ;10000001 -> PRIMER BIT MEANS ENABLE INTERRUPT, NEXT 7 BITS MEAN INTERRUPT NUMBER (Nº: 1)
            MOVE.L #20,D3 ; INTERRUPCIÓN CADA 20MS (50FPS)
            TRAP #15
            
            ;CLEAR INTERRUPT COUNTER
            CLR.B (SCRINTCT)
            
            MOVEM.L (A7)+,D0-D1
            
            RTS


; -----------------------------------------------------------------------------
SCRPLOT: 
; TRAP SERVICE ROUTINE IN CHARGE OF VISUALIZING CURRENT FRAME AND CLEARING
; BUFFER FOR THE NEXT ONE.
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            MOVEM.W D0-D1,-(A7)
            ; SWITCH BUFFERS / UPDATE DOUBLE BUFFER
            MOVE.B  #94,D0                  ; UPDATE DOUBLE BUFFER
            TRAP    #15
            ; CLEAR HIDDEN BUFFER
            MOVE.W  #$FF00,D1
            MOVE.B  #11,D0
            TRAP    #15
            
            MOVEM.W (A7)+,D0-D1
            RTE

; -----------------------------------------------------------------------------
SCRTIM:
; TIMED INTERRUPT SERVICE ROUTINE
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            ADDQ.B #1,(SCRINTCT)
            RTE

; -----------------------------------------------------------------------------
KBDINIT:
; INIT KEYBOARD
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            CLR.B (KBDVAL)
            CLR.B (KBDEDGE)
            RTS

; -----------------------------------------------------------------------------
KBDUPD: ; PARA AÑADIR MÁS TECLAS, REVISAR TUT10.mkv
; UPDATE KEYBOARD INFO.
; 3 -> DOWN
; 2 -> RIGHT
; 1 -> UP
; 0 -> LEFT
; BUFFER FOR THE NEXT ONE.
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
            MOVEM.L D0-D3,-(A7)
            ; READ FIRST PART
            MOVE.B #19,D0
            MOVE.L #KBDDOWN<<24|KBDRIGHT<<16|KBDUP<<8|KBDLEFT,D1
            TRAP #15
            
            ;CONVERT TO DESIRED FORMAT
            MOVE.W #3,D3
.FORMATLOOP LSL.L #8,D1
            ROXL.B #1,D2
            DBRA.W D3,.FORMATLOOP

            ;COMPUTE KBDEDGE
            MOVE.B (KBDVAL),D0
            NOT.B D0
            AND.B D2,D0
            MOVE.B D0,(KBDEDGE)
            
            ;MOVE KBDVAL
            MOVE.B D2,(KBDVAL)
            
            MOVEM.L (A7)+,D0-D3
            RTE
            
; RUTINA PARA CARGAR ARCHIVO PACMAN
; -----------------------------------------------------------------------------
PACMAN_fLOAD:
; CARGAR ARCHIVO PACMAN.BIN Y GUARDAR EN BUFFER // CARGAR FANTASMA.BIN
; INPUT    - NONE
; OUTPUT   - NONE
; MODIFIES - NONE
; -----------------------------------------------------------------------------
    ;GUARDAR REGISTROS USADOS EN LA PILA
    MOVE.L D0,-(A7) ; D0 -> stack
    MOVE.L D2,-(A7) ; D2 -> stack
    MOVE.L A1,-(A7) ; A1 -> stack 

    ;abrir archivo (PACMAN.bin)
    lea PAC_filename,a1
    move.w #51,d0
    TRAP #15
    
    ;leer y guardar en 'PAC_buffer'
    move.l #PAC_filesize,d2
    lea PAC_buffer,a1
    move.w #53,d0
    trap #15
    
    ;abrir archivo (FANTASMA.bin)
    lea GHOST_filename,a1
    move.w #51,d0
    TRAP #15
    
    ;leer y guardar en 'GHOST_buffer'
    move.l #GHOST_filesize,d2
    lea GHOST_buffer,a1
    move.w #53,d0
    trap #15
    
    MOVE.L (A7)+,A1 ; stack -> A1    
    MOVE.L (A7)+,D2 ; stack -> D2
    MOVE.L (A7)+,D0 ; stack -> D0
    RTS












*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
