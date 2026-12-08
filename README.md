# Estructura de Computadores II - Pacman en ensamblador 68k

Práctica de la asignatura **Estructura de Computadores II** del Grado en Ingeniería Informática (curso 2023-24).

Implementación de un clon de **Pacman** en ensamblador para el microprocesador **Motorola 68000**, usando el simulador **EASy68K**.

![Captura del juego](screenshot_UIBman.png)

## Descripción

El jugador controla a Pacman con las teclas de dirección (`←`, `→`, `↑`, `↓`) y debe comer todos los puntos del mapa sin tocar a ningún fantasma. La puntuación máxima posible es de **243** puntos; alcanzarla se considera victoria. Tocar un fantasma termina la partida.

El juego incluye:

- pantalla de inicio con mensaje de bienvenida y sonido de introducción,
- mapa con puntos de comida y paredes,
- movimiento de Pacman en las cuatro direcciones,
- fantasmas con actualización de posición,
- detección de colisiones,
- marcador de puntuación,
- pantalla de fin de partida (victoria o derrota) con puntuación final.

## Características implementadas

Además del núcleo del juego, se implementaron dos características opcionales:

1. **Uso de ficheros**: carga de los sprites `PACMAN.bin` y `FANTASMA.bin` desde disco mediante traps del sistema (`PACMAN_FLOAD` en `SYSTEM.X68`).
2. **Visualización de imágenes**: dibujado de sprites píxel a píxel a partir de buffers cargados en memoria, con cambio de orientación de dibujado para Pacman según la dirección de movimiento.

Las imágenes se almacenan en formato de 4 bytes por píxel:

- 1 byte de control (`00000000` = continúa la línea, `00000001` = nueva línea),
- 1 byte de azul,
- 1 byte de verde,
- 1 byte de rojo.

Cada sprite es de `20 x 20`, por lo que ocupa `400 * 4 = 1600` bytes.

## Estructura del repositorio

```text
.
├── CONST.X68          # Constantes del juego (incluye buffer de ficheros)
├── FANTASMA.bin       # Sprite del fantasma (1600 B)
├── GHOSTS.X68         # Actualización y dibujado de fantasmas
├── INTRO.wav          # Sonido de introducción
├── MAIN.X68           # Punto de entrada del programa
├── MAP.X68            # Actualización y dibujado del mapa
├── MENU.X68           # Pantalla de inicio y pantalla de fin de partida
├── PACMAN.bin         # Sprite de Pacman (1600 B)
├── PACMAN.X68         # Lógica, dibujado y colisiones de Pacman
├── SYSCONST.X68       # Dimensiones de ventana y códigos de teclas
├── SYSTEM.X68         # Instalación de traps, teclado y carga de ficheros
├── SYSVAR.X68         # Variables del sistema (contador de interrupciones, teclado)
├── VARS.X68           # Variables del juego (posiciones, puntuación, etc.)
└── README.md
```

## Tecnologías y herramientas

- Lenguaje ensamblador del procesador **Motorola 68000**.
- Simulador **EASy68K**
- Ficheros binarios de sprites generados a partir de imágenes JPG mediante un script auxiliar en Python (no incluido).

## Ejecución

1. Abrir `MAIN.X68` en **EASy68K**.
2. Ensamblar el proyecto (esto genera `MAIN.S68` y `MAIN.L68`).
3. Ejecutar el programa en el simulador.
4. Pulsar la flecha hacia abajo en la pantalla de bienvenida para comenzar la partida.
5. Moverse con las teclas de dirección y comer todos los puntos evitando a los fantasmas.

> El sonido de introducción (`INTRO.wav`) requiere que el simulador tenga habilitada la reproducción de audio.

## Observaciones adicionales

- La lógica del mapa se basa en bytes con la estructura `00000UFL`:
  - `U`: línea superior,
  - `F`: comida,
  - `L`: línea izquierda.
- El dibujado de Pacman ajusta las coordenadas según la orientación para que el cambio de dirección no afecte a la detección de la celda actual.
- El proyecto está pensado para ejecutarse en EASy68K; no es portable directamente a otros entornos sin adaptar los traps y las rutinas de sistema.