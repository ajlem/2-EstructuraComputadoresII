*-----------------------------------------------------------
* GAME VARIABLES
*-----------------------------------------------------------

    ;PACMAN
PACMAN_x    DC.W    5  ; Pacman X coordinate
PACMAN_y    DC.W    5 ; Pacman Y coordinate
PACVEL_X    DC.W    1  ; Pacman X speed
PACVEL_Y    DC.W    1  ; Pacman Y speed
PACORIEN    DC.W    2 ; Pacman 'mouth' orientation (0=Left, 1=Down, 2=Right, 3=Up)

REAL_PACX   DC.W    5  ; Adjusted pacman X coordinate
REAL_PACY   DC.W    5  ; Adjusted pacman Y coordinate

NSQUARES_X      DS.W 1 ; multiplicador cuadrados X
PACREL_X     DS.W 1 ; X en relacion al cuadrado actual
NSQUARES_Y      DS.W 1 ; multiplicador cuadrados Y
PACREL_Y     DS.W 1 ; Y en relacion al cuadrado actual

SQUARE_LOC    DS.W 1 ; In which square of the grid are we?

GAME_SCORE    DC.W    0 ; GAME SCORE. INITIALLY ZERO.


; ghosts
PAC_COLLISIONED DC.W 0 ; Has Pac collisioned with a ghost?

GHOST1_x    DC.W    5  ; Pacman X coordinate
GHOST1_y    DC.W    5 ; Pacman Y coordinate
GHOST1_PATHN    DC.W    1 ; Possible paths: 1, 2, 3, 4

GHOST2_x    DC.W    309  ; Pacman X coordinate
GHOST2_y    DC.W    72 ; Pacman Y coordinate
GHOST2_PATHN    DC.W    1 ; Possible paths: 1, 2

GHOST3_x    DC.W    9  ; Pacman X coordinate
GHOST3_y    DC.W    233 ; Pacman Y coordinate
GHOST3_PATHN    DC.W    1 ; Possible paths: 1, 2

; MENU
MENU_ENABLE     DC.W 1 ; First starts off enabled

;.....







*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
